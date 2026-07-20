import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:file_picker/file_picker.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:image/image.dart' as img;
import 'package:thermal_printer_flutter/thermal_printer_flutter.dart'
    as thermal;

import '../printing/bluetooth_printer_controller.dart';
import '../shared/app_theme.dart';

/// Simulates gray and transparency on black-and-white thermal paper with
/// Floyd-Steinberg error diffusion.
/// A standalone manual print harness — deliberately separate from
/// `PrinterSetupPage`, from `BoothSettings` (it never reads or writes
/// `printerAddress`/`printerName`/`paperWidth`/`printerDotWidth`), and from
/// `BluetoothPrinterController.printImage`'s whole processing pipeline.
///
/// No resize/contrast/grayscale/dither filtering and no chunked, paced
/// writes — just `esc_pos_utils_plus`'s own built-in `Generator.image()`
/// (the library's stock ESC * bit-image encoder, untouched) sent to the
/// printer as a single `writeBytes` call, to test the printer with the
/// fewest possible moving parts while debugging print-quality issues,
/// independent of the guest flow's theme/copies/confirm-dialog machinery.
class PrintTestPage extends StatefulWidget {
  const PrintTestPage({required this.printer, super.key});

  final BluetoothPrinterController printer;

  @override
  State<PrintTestPage> createState() => _PrintTestPageState();
}

class _PrintTestPageState extends State<PrintTestPage> {
  List<PrinterDevice>? _devices;
  Object? _loadError;
  Object? _printError;
  bool _printing = false;
  String? _testPrinterAddress;
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  final _alternativePrinter = thermal.ThermalPrinterFlutter();

  // The booth and RP30SG installation use 80 mm paper. Keeping this aligned
  // with the production default avoids accidentally testing a 576-dot head
  // with the 58 mm / 384-dot format.
  int _paperWidthMm = 80;

  @override
  void initState() {
    super.initState();
    widget.printer.refreshConnectionStatus();
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    setState(() {
      _devices = null;
      _loadError = null;
    });
    try {
      final devices = await widget.printer.pairedDevices();
      if (!mounted) return;
      setState(() => _devices = devices);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error);
    }
  }

  Future<void> _connect(PrinterDevice device) async {
    setState(() => _printError = null);
    try {
      final connected = await widget.printer.connect(device.address);
      if (!connected && mounted) {
        setState(() => _printError =
            'Could not connect to ${device.name}. Make sure it is powered on and in range.');
      } else if (connected) {
        _testPrinterAddress = device.address;
      }
    } catch (error) {
      if (mounted) setState(() => _printError = error);
    }
  }

  Future<void> _selectImage() async {
    setState(() => _printError = null);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['png', 'jpg', 'jpeg'],
        withData: true,
      );
      if (result == null || !mounted) return;
      final file = result.files.single;
      final bytes = file.bytes;
      if (bytes == null || img.decodeImage(bytes) == null) {
        throw StateError('Select a valid PNG or JPG image.');
      }
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = file.name;
      });
    } catch (error) {
      if (mounted) setState(() => _printError = error);
    }
  }

  Future<void> _print() async {
    final address = _testPrinterAddress ?? widget.printer.connectedAddress;
    if (address == null) {
      setState(() => _printError = 'Not connected to a printer.');
      return;
    }
    setState(() {
      _printing = true;
      _printError = null;
    });
    try {
      // This page deliberately uses a separate Bluetooth Classic driver from
      // the production print path. Close the old socket first so both Android
      // plugins do not compete for the printer's RFCOMM connection.
      await widget.printer.disconnect();
      final target = thermal.Printer(
        type: thermal.PrinterType.bluetooth,
        name: 'RP30SG test printer',
        bleAddress: address,
      );
      final connected = await _alternativePrinter.connect(printer: target);
      if (!connected) {
        throw StateError('The alternate printer driver could not connect.');
      }

      final imageBytes = _selectedImageBytes ??
          (await rootBundle.load('assets/images/print_test.png'))
              .buffer
              .asUint8List();
      // Share the exact production processing path. This makes the test page
      // a real comparison for Theme Effects: same width, resize, and
      // Floyd-Steinberg dither before the same ESC/POS raster command.
      final processed = await widget.printer.prepareImageForPrint(
        imageBytes,
        paperWidthMm: _paperWidthMm,
        dotWidthOverride: _paperWidthMm >= 80 ? 576 : 384,
        contrastPercent: 100,
      );
      final dithered = img.decodePng(processed);
      if (dithered == null) {
        throw StateError('Could not process the test image.');
      }
      final profile = await CapabilityProfile.load();
      final generator = Generator(
        _paperWidthMm >= 80 ? PaperSize.mm80 : PaperSize.mm58,
        profile,
      );
      final bytes = <int>[
        ...generator.reset(),
        ...generator.imageRaster(dithered),
        // The cut command comes only after every raster row, so the printer
        // completes the full image before separating the receipt.
        ...generator.feed(3),
        ...generator.cut(),
      ];
      await _alternativePrinter.printBytes(
        bytes: bytes,
        printer: target,
      );
    } catch (error) {
      if (mounted) setState(() => _printError = error);
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Manual print test'),
          actions: [
            IconButton(
              tooltip: 'Refresh paired devices',
              onPressed: _loadDevices,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: AnimatedBuilder(
          animation: widget.printer,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _Section(
                title: 'Connection',
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      widget.printer.isConnected
                          ? Icons.print_rounded
                          : Icons.print_disabled_rounded,
                      color: widget.printer.isConnected
                          ? AppColors.success
                          : AppColors.secondaryGray,
                    ),
                    title: Text(widget.printer.isConnected
                        ? 'Connected'
                        : 'Not connected'),
                    subtitle: widget.printer.connectedAddress == null
                        ? null
                        : Text(widget.printer.connectedAddress!),
                    trailing: widget.printer.isConnected
                        ? IntrinsicWidth(
                            child: TextButton(
                              onPressed: widget.printer.disconnect,
                              child: const Text('DISCONNECT'),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 8),
                  if (_loadError != null)
                    Text('Could not list paired devices: $_loadError',
                        style: const TextStyle(color: AppColors.error))
                  else if (_devices == null)
                    const Center(
                        child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ))
                  else if (_devices!.isEmpty)
                    const Text(
                        'No paired Bluetooth devices found. Pair the printer '
                        'in your device\'s system Bluetooth settings first.')
                  else
                    ..._devices!.map((device) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          leading: const Icon(Icons.bluetooth_rounded),
                          title: Text(device.name),
                          subtitle: Text(device.address),
                          trailing: widget.printer.isConnected &&
                                  widget.printer.connectedAddress ==
                                      device.address
                              ? const Icon(Icons.check_circle_rounded,
                                  color: AppColors.success)
                              : IntrinsicWidth(
                                  child: TextButton(
                                    onPressed: widget.printer.isBusy
                                        ? null
                                        : () => _connect(device),
                                    child: const Text('CONNECT'),
                                  ),
                                ),
                        )),
                ],
              ),
              _Section(
                title: 'Print parameters',
                children: [
                  const Text('Paper width'),
                  const SizedBox(height: 4),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 58, label: Text('58 mm')),
                      ButtonSegment(value: 80, label: Text('80 mm')),
                    ],
                    selected: {_paperWidthMm},
                    onSelectionChanged: (selection) =>
                        setState(() => _paperWidthMm = selection.first),
                  ),
                ],
              ),
              _Section(
                title: 'Test image',
                children: [
                  OutlinedButton.icon(
                    onPressed: _printing ? null : _selectImage,
                    icon: const Icon(Icons.folder_open_rounded),
                    label: const Text('SELECT IMAGE FILE'),
                  ),
                  if (_selectedImageName != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedImageName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        IntrinsicWidth(
                          child: TextButton(
                            onPressed: _printing
                                ? null
                                : () => setState(() {
                                      _selectedImageBytes = null;
                                      _selectedImageName = null;
                                    }),
                            child: const Text('USE DEFAULT'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    child: _selectedImageBytes == null
                        ? Image.asset('assets/images/print_test.png')
                        : Image.memory(_selectedImageBytes!),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedImageBytes == null
                        ? 'Using the bundled alignment image. Select a PNG or '
                            'JPG above to print your own image instead.'
                        : 'The selected image is resized to the paper width '
                            'and dithered for thermal printing.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              if (_printError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text('$_printError',
                      style: const TextStyle(color: AppColors.error)),
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _printing ? null : _print,
                  icon: _printing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.print_rounded),
                  label: Text(_printing ? 'PRINTING...' : 'PRINT'),
                ),
              ),
            ],
          ),
        ),
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      );
}
