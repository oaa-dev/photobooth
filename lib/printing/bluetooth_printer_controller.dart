import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:permission_handler/permission_handler.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:thermal_printer_flutter/thermal_printer_flutter.dart'
    as thermal;
import 'package:thermal_printer_plus/thermal_printer.dart' as usb;

/// A paired Bluetooth printer, as reported by the OS.
class PrinterDevice {
  const PrinterDevice({required this.name, required this.address});

  final String name;
  final String address;
}

/// A USB-attached printer, as reported by the OS. Wired connections use
/// `thermal_printer_plus` (a separate plugin from the Bluetooth path above —
/// `thermal_printer_flutter`'s own USB support is a no-op stub on Android),
/// since it has a real Android USB Host implementation.
class UsbPrinterDevice {
  const UsbPrinterDevice({
    required this.name,
    required this.vendorId,
    required this.productId,
    required this.manufacturer,
  });

  final String name;
  final String vendorId;
  final String productId;
  final String manufacturer;
}

/// Standard 203dpi thermal print-head dot widths for the two paper profiles
/// this app supports (`BoothSettings.paperWidth`).
int _dotsForPaperWidth(int paperWidthMm) => paperWidthMm >= 80 ? 576 : 384;

/// The standard thermal-photo pipeline: decode → resize to the printer's
/// dot width → contrast adjustment → grayscale. Returns the result
/// re-encoded as PNG bytes.
///
/// Thermal printers are 1-bit devices, so [_encodeEscStarBands] applies its
/// own bare luminance-128 threshold per pixel to this grayscale image —
/// there is no dithering step here to turn gradients into a black/white dot
/// pattern first, so midtones crush to solid black or blank white on paper.
/// That crush is deliberately accepted for now, while isolating the
/// horizontal-stripe bug: dithered noise made it hard to tell whether a
/// stripe came from the image data itself or from the band/transmission
/// pipeline. Once stripes are fixed, dithering (see git history / prior
/// conversation for the Floyd-Steinberg implementation) should come back
/// for real prints — plain grayscale loses real detail on 1-bit hardware.
///
/// The resize also works around a real bug in `esc_pos_utils_plus` 2.0.4's
/// `_toRasterFormat`: when the image width isn't a multiple of 8 it pads
/// via `List<int>.filled(...)` (fixed-length) then calls `.insertAll()` on
/// it, throwing `Cannot add to a fixed-length list`. [dots] is always a
/// multiple of 8 here, so that branch never runs.
///
/// Runs on a background isolate via [compute] — this is real per-pixel CPU
/// work that would visibly freeze the UI isolate on a full composed image.
/// Only [Uint8List]s cross the isolate boundary.
Uint8List _processForThermalPrint(
    (Uint8List imageBytes, int dots, int contrastPercent, int brightnessPercent)
        job) {
  final (imageBytes, dots, contrastPercent, brightnessPercent) = job;
  final decoded = img.decodeImage(imageBytes);
  if (decoded == null) {
    throw StateError('Could not decode the composed print image.');
  }

  var image = img.copyResize(decoded, width: dots);
  if (contrastPercent != 100) {
    // package:image semantics: 100 = unchanged, <100 less, >100 more.
    image = img.contrast(image, contrast: contrastPercent.clamp(0, 200));
  }
  if (brightnessPercent != 100) {
    // Lightening pushes more pixels above the ditherer's 128 threshold, so
    // less ink gets laid down — the owner's Print brightness slider maps
    // -50..50 to 50..150 here, the same convention as contrast above.
    // package:image semantics: 1.0 unchanged, <1.0 darker, >1.0 lighter.
    image = img.adjustColor(image, brightness: brightnessPercent / 100);
  }
  // Keep this identical to Manual Print Test: resize, then apply
  // Floyd-Steinberg directly.  The ditherer obtains luminance itself, so a
  // separate grayscale pass only rounds image data and softens fine detail.
  return Uint8List.fromList(img.encodePng(_ditherForThermalPrint(image)));
}

/// Simulates gray and transparency on the printer's black/white thermal
/// head with Floyd-Steinberg error diffusion. Transparent pixels are blended
/// onto the white receipt paper before their brightness is distributed.
img.Image _ditherForThermalPrint(img.Image source) {
  final width = source.width;
  final height = source.height;
  final luminance = List<double>.filled(width * height, 255);
  final output = img.Image(width: width, height: height);

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final pixel = source.getPixel(x, y);
      final alpha = pixel.a / 255;
      luminance[y * width + x] = pixel.luminance * alpha + 255 * (1 - alpha);
    }
  }

  void addError(int x, int y, double error) {
    if (x >= 0 && x < width && y >= 0 && y < height) {
      luminance[y * width + x] += error;
    }
  }

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final index = y * width + x;
      final oldValue = luminance[index].clamp(0, 255).toDouble();
      final newValue = oldValue < 128 ? 0.0 : 255.0;
      final error = oldValue - newValue;
      output.setPixelRgb(x, y, newValue, newValue, newValue);
      addError(x + 1, y, error * 7 / 16);
      addError(x - 1, y + 1, error * 3 / 16);
      addError(x, y + 1, error * 5 / 16);
      addError(x + 1, y + 1, error * 1 / 16);
    }
  }

  return output;
}

/// `ESC 3 24` — set the line feed distance to 24 dots, so the LF ending
/// each 24-dot-tall `ESC *` band advances the paper by exactly one band and
/// consecutive bands butt together seamlessly. Some low-cost printer
/// firmware advances automatically after a 24-dot `ESC *` image; for those
/// devices a following LF would advance a second time and create a blank
/// strip between bands, so no LF is emitted by the encoder below.
const _escStarLineSpacing = [0x1b, 0x33, 24];

/// `ESC 2` — restore the printer's default line spacing for whatever prints
/// next (text footer, another job).
const _escStarResetSpacing = [0x1b, 0x32];

/// Bytes in one encoded `ESC *` band for a [width]-dot image: 5 command
/// bytes + 3 data bytes per column. Every band produced by
/// [_encodeEscStarBands] has exactly this size (partial last bands are
/// padded with white), which is what lets [BluetoothPrinterController]
/// split the blob back into bands without re-parsing it.
int _escStarBandStride(int width) => width * 3 + 5;

/// Encodes [src] — grayscale, hard-thresholded per pixel at luminance 128 —
/// as consecutive hand-rolled `ESC *` (bit image, m=33: 24-dot double
/// density) commands,
/// one per 24 image rows, concatenated into a single blob.
///
/// Hand-rolled rather than `Generator.image()`/`imageRaster()` because this
/// printer's firmware garbles `GS v 0` raster blocks (sheared strips,
/// raster bytes printed as garbage text) even when the sent bytes are
/// verified-correct, while plain text always prints fine — and the
/// library's own `ESC *` path does internal invert/flip/rotate gymnastics
/// and sets line spacing in ways that are hard to trust on clone firmware.
/// `ESC *` is the oldest, most universally implemented ESC/POS bitmap
/// command; encoding it ourselves makes the bytes fully deterministic:
/// bit 7 of each data byte is the topmost dot of its 8-row group, three
/// groups stack to 24 rows per band, columns run left to right. Do not append
/// LF: the target printer advances after every bitmap command itself.
Uint8List _encodeEscStarBands(img.Image src) {
  final width = src.width;
  final height = src.height;
  final stride = _escStarBandStride(width);
  final bandCount = (height + 23) ~/ 24;
  final out = Uint8List(bandCount * stride);

  var offset = 0;
  for (var bandTop = 0; bandTop < height; bandTop += 24) {
    out[offset++] = 0x1b; // ESC
    out[offset++] = 0x2a; // '*'
    out[offset++] = 33; // m = 33: 24-dot double density
    out[offset++] = width & 0xff; // nL
    out[offset++] = (width >> 8) & 0xff; // nH
    for (var x = 0; x < width; x++) {
      for (var group = 0; group < 3; group++) {
        var packed = 0;
        for (var bit = 0; bit < 8; bit++) {
          final y = bandTop + group * 8 + bit;
          if (y >= height) break; // rows past the image stay white
          if (src.getPixel(x, y).luminance < 128) {
            packed |= 0x80 >> bit;
          }
        }
        out[offset++] = packed;
      }
    }
  }
  return out;
}

/// Encodes a grayscale image into standard `GS v 0` raster-image commands.
/// A separate command is made for every 24 rows so inexpensive Bluetooth
/// printers never have to buffer a whole photo before starting to print.
List<Uint8List> _encodeGsV0RasterBands(Uint8List processedPngBytes) {
  final src = img.decodePng(processedPngBytes);
  if (src == null) {
    throw StateError('Could not decode the processed test image.');
  }

  const bandHeight = 24;
  final bytesPerRow = (src.width + 7) ~/ 8;
  final bands = <Uint8List>[];
  for (var top = 0; top < src.height; top += bandHeight) {
    final height = (src.height - top).clamp(0, bandHeight).toInt();
    final band = Uint8List(8 + bytesPerRow * height);
    band[0] = 0x1d; // GS
    band[1] = 0x76; // v
    band[2] = 0x30; // 0
    band[3] = 0; // normal mode
    band[4] = bytesPerRow & 0xff;
    band[5] = (bytesPerRow >> 8) & 0xff;
    band[6] = height & 0xff;
    band[7] = (height >> 8) & 0xff;

    var offset = 8;
    for (var y = top; y < top + height; y++) {
      for (var xByte = 0; xByte < bytesPerRow; xByte++) {
        var packed = 0;
        for (var bit = 0; bit < 8; bit++) {
          final x = xByte * 8 + bit;
          if (x < src.width && src.getPixel(x, y).luminance < 128) {
            packed |= 0x80 >> bit;
          }
        }
        band[offset++] = packed;
      }
    }
    bands.add(band);
  }
  return bands;
}

/// Wraps `print_bluetooth_thermal` behind a `ChangeNotifier`, matching this
/// app's `SettingsController` pattern (constructor-injected, not a
/// global/singleton — see `CLAUDE.md`).
class BluetoothPrinterController extends ChangeNotifier {
  bool _connected = false;
  String? _connectedAddress;
  bool _busy = false;
  final _rasterPrinter = thermal.ThermalPrinterFlutter();

  // Wired (USB) connection state. Non-null means the active connection is
  // USB, not Bluetooth — set by [connectUsb], cleared by [disconnect].
  usb.UsbPrinterConnector? _usbConnector;

  bool get isConnected => _connected;
  String? get connectedAddress => _connectedAddress;
  bool get isBusy => _busy;

  /// True when the active connection (if any) is the wired USB path rather
  /// than Bluetooth — callers that need to know the transport (e.g. Printer
  /// Setup's status display) check this alongside [isConnected].
  bool get isUsbConnected => _usbConnector != null;

  Future<bool> get bluetoothEnabled => PrintBluetoothThermal.bluetoothEnabled;

  /// `print_bluetooth_thermal` only *checks* the Android 12+ runtime
  /// Bluetooth permission (`isPermissionBluetoothGranted`) — it never
  /// requests it, so without this the paired-device list silently comes
  /// back empty on Android 12+ even when a printer is genuinely paired.
  /// A no-op on Android <12 / iOS, where these permissions don't apply.
  Future<bool> requestPermissions() async {
    final statuses = await [
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
    ].request();
    return statuses.values.every((status) => status.isGranted);
  }

  /// Asks the OS not to kill this app's process (and with it, the open
  /// Bluetooth socket) while backgrounded or idle. Standard Android Doze
  /// already exempts a foreground app, but OEM battery managers — MIUI/
  /// HyperOS on Xiaomi/Redmi devices in particular — apply their own,
  /// stricter background-kill policy on top that silently drops idle
  /// Bluetooth connections (`CONNECTION_TERMINATED_BY_LOCAL_HOST`) even
  /// while the app is alive, which is what caused prints to fail with "lost
  /// connection to the printer" despite the printer itself never going
  /// away. This requests the standard Android exemption; call it once a
  /// printer is paired, from the owner-only Printer Setup screen, since it
  /// prompts a system dialog. A no-op (returns granted) on platforms
  /// without this permission, e.g. iOS.
  Future<void> requestIgnoreBatteryOptimizations() async {
    await Permission.ignoreBatteryOptimizations.request();
  }

  Future<List<PrinterDevice>> pairedDevices() async {
    final granted = await requestPermissions();
    if (!granted) {
      throw StateError(
          'Bluetooth permission was denied. Enable it for this app in system settings.');
    }

    final devices = await PrintBluetoothThermal.pairedBluetooths;
    return devices
        .map((device) =>
            PrinterDevice(name: device.name, address: device.macAdress))
        .toList();
  }

  Future<bool> connect(String address) async {
    _busy = true;
    notifyListeners();
    try {
      await requestPermissions();
      final connected =
          await PrintBluetoothThermal.connect(macPrinterAddress: address);
      _connected = connected;
      _connectedAddress = connected ? address : null;
      _usbConnector = null;
      return connected;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Lists USB printers currently attached (and granted OS permission), via
  /// `thermal_printer_plus` — `thermal_printer_flutter`'s own USB support is
  /// a no-op stub on Android.
  Future<List<UsbPrinterDevice>> usbPairedDevices() async {
    final discovered = await usb.UsbPrinterConnector.discoverPrinters();
    return discovered
        .map((device) => UsbPrinterDevice(
              name: device.detail.product.isNotEmpty
                  ? device.detail.product
                  : device.name,
              vendorId: device.detail.vendorId,
              productId: device.detail.productId,
              manufacturer: device.detail.manufacturer,
            ))
        .toList();
  }

  Future<bool> connectUsb(UsbPrinterDevice device) async {
    _busy = true;
    notifyListeners();
    try {
      final connector = usb.UsbPrinterConnector.Android(
        vendorId: device.vendorId,
        productId: device.productId,
      );
      final connected = await connector.connect(usb.UsbPrinterInput(
        vendorId: device.vendorId,
        productId: device.productId,
      ));
      if (connected) {
        // A USB connection replaces any active Bluetooth one.
        await PrintBluetoothThermal.disconnect;
        _connected = true;
        _connectedAddress = '${device.vendorId}:${device.productId}';
        _usbConnector = connector;
      }
      return connected;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    if (_usbConnector != null) {
      await _usbConnector!.disconnect();
      _usbConnector = null;
    } else {
      final address = _connectedAddress;
      if (address != null) {
        await _rasterPrinter.disconnect(
          printer: thermal.Printer(
            type: thermal.PrinterType.bluetooth,
            bleAddress: address,
          ),
        );
      }
      await PrintBluetoothThermal.disconnect;
    }
    _connected = false;
    _connectedAddress = null;
    notifyListeners();
  }

  /// Re-checks the live OS connection state — the app may have lost the
  /// connection (printer powered off, out of range) without going through
  /// `disconnect()`. USB has no equivalent live query, so this trusts the
  /// in-memory connector while one is held.
  Future<bool> refreshConnectionStatus() async {
    if (_usbConnector != null) {
      return _connected;
    }
    _connected = await PrintBluetoothThermal.connectionStatus;
    if (!_connected) {
      _connectedAddress = null;
    }
    notifyListeners();
    return _connected;
  }

  /// Runs the full thermal pipeline (resize → contrast → grayscale, see
  /// [_processForThermalPrint]) on [pngBytes] and returns the
  /// processed PNG — the *exact* image [printImage] will send. Callers show
  /// this to the user for confirmation before printing.
  ///
  /// [contrastPercent] and [brightnessPercent] use `package:image`
  /// semantics: 100 = unchanged, above 100 boosts (the owner's Contrast/
  /// Print brightness sliders each map -50..50 → 50..150).
  Future<Uint8List> prepareImageForPrint(
    Uint8List pngBytes, {
    required int paperWidthMm,
    int? dotWidthOverride,
    int contrastPercent = 100,
    int brightnessPercent = 100,
  }) {
    final dots = dotWidthOverride ?? _dotsForPaperWidth(paperWidthMm);
    return compute(_processForThermalPrint,
        (pngBytes, dots, contrastPercent, brightnessPercent));
  }

  /// Sends [processedPngBytes] — the output of [prepareImageForPrint],
  /// already sized to the printer's dot width and converted to grayscale —
  /// to the printer [copies] times as ESC/POS raster commands
  /// over the active Bluetooth connection. No further image processing
  /// happens here, so what the user approved in the preview is exactly what
  /// gets sent.
  ///
  /// Throws a [StateError] if the image can't be decoded or the printer
  /// doesn't acknowledge a write — callers should catch this and show the
  /// guest a retry/error state rather than assume success.
  Future<void> printImage(
    Uint8List processedPngBytes, {
    required int copies,
    required int paperWidthMm,
    void Function(int copiesDone)? onCopyPrinted,
  }) async {
    // Cheap printers commonly drop the connection when idle (or after a
    // prior failed job), but our in-memory `isConnected` flag only reflects
    // whatever the last explicit connect/disconnect call told us — it goes
    // stale silently. Re-check the live OS state before spending time
    // generating bytes we can't actually send.
    final address = _connectedAddress;
    if (address == null) {
      throw StateError(
          'The printer is not connected. Please reconnect it in Printer Setup and try again.');
    }

    final image = img.decodePng(processedPngBytes);
    if (image == null) {
      throw StateError('Could not decode the processed print image.');
    }
    final profile = await CapabilityProfile.load();
    final generator = Generator(
      paperWidthMm >= 80 ? PaperSize.mm80 : PaperSize.mm58,
      profile,
    );
    final jobBytes = [
      ...generator.reset(),
      ...generator.imageRaster(image),
      ...generator.feed(3),
      ...generator.cut(),
    ];

    if (_usbConnector != null) {
      // The wired connection's much higher throughput keeps the printer's
      // tiny receive buffer fed continuously — unlike Bluetooth Classic,
      // which can stall mid-image waiting for the buffer to drain and leave
      // a visible line where the head stopped and restarted.
      for (var copy = 1; copy <= copies; copy++) {
        final sent = await _usbConnector!.send(jobBytes);
        if (!sent) {
          throw StateError(
              'The printer did not acknowledge the USB write. Check the cable and try again.');
        }
        onCopyPrinted?.call(copy);
      }
      return;
    }

    final target = thermal.Printer(
      type: thermal.PrinterType.bluetooth,
      name: 'Thermal printer',
      bleAddress: address,
    );
    await PrintBluetoothThermal.disconnect;
    final connected = await _rasterPrinter.connect(printer: target);
    if (!connected) {
      throw StateError('Could not connect to the printer for raster printing.');
    }
    // `thermal_printer_flutter` repeats this complete payload in Dart and
    // writes it to Bluetooth as one job. Do not call printBytes once per
    // copy: an idle gap between separate jobs can cause the printer to stop
    // and resume, leaving a visible boundary on the next receipt.
    await _rasterPrinter.printBytes(
      bytes: jobBytes,
      printer: target,
      copies: copies,
    );
    for (var copy = 1; copy <= copies; copy++) {
      onCopyPrinted?.call(copy);
    }
  }

  /// Test-only image path using the standard ESC/POS `GS v 0` raster command
  /// rather than the app's normal `ESC *` band command. It is intentionally
  /// separate from [printImage] so a hardware experiment cannot alter guest
  /// prints until it has been verified on the actual printer.
  Future<void> printRasterImageForTest(
    Uint8List pngBytes, {
    required int paperWidthMm,
  }) async {
    final stillConnected = await refreshConnectionStatus();
    if (!stillConnected) {
      throw StateError(
          'The printer is not connected. Please reconnect it and try again.');
    }

    final dots = _dotsForPaperWidth(paperWidthMm);
    final processed = await compute(
      _processForThermalPrint,
      (pngBytes, dots, 100, 100),
    );
    final bands = await compute(_encodeGsV0RasterBands, processed);
    final profile = await CapabilityProfile.load();
    final generator = Generator(
      paperWidthMm >= 80 ? PaperSize.mm80 : PaperSize.mm58,
      profile,
    );

    await _writeChunked(
      generator.reset(),
      errorContext: 'the raster-image test',
    );
    for (final band in bands) {
      await _writeChunked(band, errorContext: 'the raster-image test');
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
    await _writeChunked(
      [...generator.feed(2), ...generator.cut()],
      errorContext: 'the raster-image test',
    );
  }

  /// A plain text-only print, for confirming a paired printer actually
  /// works from the owner's printer setup screen — no composed image
  /// required.
  Future<void> printTestPage({required int paperWidthMm}) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(
      paperWidthMm >= 80 ? PaperSize.mm80 : PaperSize.mm58,
      profile,
    );

    final bytes = <int>[
      ...generator.reset(),
      ...generator.text(
        'TEST PRINT',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      ),
      ...generator.text(
        'Printer connection OK',
        styles: const PosStyles(align: PosAlign.center),
      ),
      ...generator.feed(2),
      ...generator.cut(),
    ];

    if (_usbConnector != null) {
      final sent = await _usbConnector!.send(bytes);
      if (!sent) {
        throw StateError(
            'The printer did not acknowledge the USB write. Check the cable and try again.');
      }
      return;
    }
    await _writeChunked(bytes, errorContext: 'the test print');
  }

  /// Prints a checkerboard at exactly [dotWidth] dots wide, for finding the
  /// printer's *actual* dot width when it isn't a standard 384/576.
  ///
  /// A raster image printed at the wrong declared width comes out as a
  /// diagonal shear (each row starts a few pixels more offset than the
  /// last, compounding down the page) rather than a clean image, since the
  /// printer wraps each row at its own real width regardless of what width
  /// we claimed. A checkerboard makes that shear immediately obvious — try
  /// candidate widths (e.g. 384, 448, 512, 576, 640) until it prints as a
  /// clean grid with no diagonal tearing, then save that width.
  Future<void> printAlignmentTestPattern({
    required int dotWidth,
    required int paperWidthMm,
  }) async {
    await printAlignmentTestPatterns(
      dotWidths: [dotWidth],
      paperWidthMm: paperWidthMm,
    );
  }

  /// Prints labeled checkerboards for several candidate print-head widths in
  /// one job. This makes physical-width calibration practical: compare the
  /// sections on a single receipt and save the width whose grid is straight.
  Future<void> printAlignmentTestPatterns({
    required List<int> dotWidths,
    required int paperWidthMm,
  }) async {
    final stillConnected = await refreshConnectionStatus();
    if (!stillConnected) {
      throw StateError(
          'The printer is not connected. Please reconnect it in Printer Setup and try again.');
    }
    if (dotWidths.isEmpty || dotWidths.any((width) => width <= 0)) {
      throw ArgumentError.value(dotWidths, 'dotWidths',
          'Provide one or more positive candidate widths.');
    }

    final profile = await CapabilityProfile.load();
    final generator = Generator(
      paperWidthMm >= 80 ? PaperSize.mm80 : PaperSize.mm58,
      profile,
    );

    for (final dotWidth in dotWidths) {
      await _writeChunked(
        [
          ...generator.reset(),
          ...generator.text(
            'ALIGNMENT TEST: $dotWidth DOTS',
            styles: const PosStyles(align: PosAlign.center, bold: true),
          ),
          ..._escStarLineSpacing,
        ],
        errorContext: 'the $dotWidth-dot alignment test',
      );

      const blockSize = 16;
      const rows = 8;
      final pattern = img.Image(width: dotWidth, height: blockSize * rows);
      for (var y = 0; y < pattern.height; y++) {
        for (var x = 0; x < dotWidth; x++) {
          final onBlock = ((x ~/ blockSize) + (y ~/ blockSize)).isEven;
          final value = onBlock ? 0.0 : 255.0;
          pattern.setPixelRgb(x, y, value, value, value);
        }
      }

      // Same hand-rolled ESC * path as [printImage], so this checkerboard
      // exercises exactly what photo printing does.
      await _writeEscStarBands(
        _encodeEscStarBands(pattern),
        errorContext: 'the $dotWidth-dot alignment test',
      );
      await _writeChunked(
        [..._escStarResetSpacing, ...generator.feed(3)],
        errorContext: 'the $dotWidth-dot alignment test',
      );
    }

    await _writeChunked(
      generator.cut(),
      errorContext: 'the alignment test patterns',
    );
  }

  /// Sends a bitmap command band at a time, giving low-buffer Bluetooth
  /// printers a chance to finish each 24-dot row before accepting the next.
  Future<void> _writeEscStarBands(
    Uint8List blob, {
    required String errorContext,
  }) async {
    final width = blob[3] | (blob[4] << 8);
    final stride = _escStarBandStride(width);
    const betweenBandsPause = Duration(milliseconds: 40);
    for (var offset = 0; offset < blob.length; offset += stride) {
      await _writeChunked(
        blob.sublist(offset, offset + stride),
        errorContext: errorContext,
      );
      await Future<void>.delayed(betweenBandsPause);
    }
  }

  /// Cheap ESC/POS Bluetooth thermal printers commonly have a tiny (roughly
  /// 1–4KB) receive buffer. A full raster image command can easily be tens
  /// of KB, and writing it in one `writeBytes` call overflows that buffer —
  /// the printer beeps an error and aborts the job instead of printing.
  /// Splitting into small chunks with a short pause between each gives the
  /// printer time to drain its buffer between writes.
  Future<void> _writeChunked(
    List<int> bytes, {
    required String errorContext,
    int chunkSize = 512,
    Duration pause = const Duration(milliseconds: 30),
    // Generous on purpose: during dense photo bands the head slows right
    // down, Bluetooth flow control back-pressures, and a single 512-byte
    // write can legitimately block for many seconds while the printer is
    // fine — merely slow. A 5s timeout here was misdiagnosing that normal
    // stall as a lost connection and aborting mid-job. The timeout only
    // exists to bound a *truly* dead socket (where the plugin's native
    // write would otherwise never complete), so it can afford to be long.
    Duration writeTimeout = const Duration(seconds: 30),
  }) async {
    for (var offset = 0; offset < bytes.length; offset += chunkSize) {
      final end = (offset + chunkSize < bytes.length)
          ? offset + chunkSize
          : bytes.length;
      bool acknowledged;
      try {
        // print_bluetooth_thermal's native side does
        // `call.arguments as List<Int>`, which throws ClassCastException if
        // the platform channel handed it a Java `byte[]` instead of a
        // `List`. The standard method codec encodes a Dart `Uint8List`
        // specifically as `byte[]` — and `bytes` here *is* a `Uint8List`
        // whenever it comes from `blob.sublist(...)` in [printImage], since
        // slicing a `Uint8List` returns another `Uint8List`. `List<int>.of`
        // copies it into a plain growable list, which the codec instead
        // sends as an `ArrayList`, matching what the plugin expects. Without
        // this, every image band write threw natively, was swallowed by the
        // catch below, and surfaced as a misleading "lost connection" error
        // even though the socket was fine.
        final chunk = List<int>.of(bytes.sublist(offset, end));
        // The plugin's native write can throw (e.g. a "Broken pipe" when
        // the printer has already dropped the connection) or, worse, never
        // complete the platform-channel call at all — the `.timeout` keeps
        // a dead write from hanging the whole print job (and the UI
        // awaiting it) forever.
        acknowledged = await PrintBluetoothThermal.writeBytes(chunk)
            .timeout(writeTimeout, onTimeout: () => false);
      } catch (_) {
        acknowledged = false;
      }
      if (!acknowledged) {
        // Whatever we thought about the connection is no longer true —
        // force the next attempt through a fresh reconnect rather than
        // retrying against a socket we now know is dead.
        _connected = false;
        _connectedAddress = null;
        notifyListeners();
        throw StateError(
            'Lost the connection to the printer while sending $errorContext. '
            'Please reconnect it in Printer Setup and try again.');
      }
      await Future<void>.delayed(pause);
    }
  }
}
