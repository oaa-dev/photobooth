import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../printing/bluetooth_printer_controller.dart';
import '../printing/print_image_capture.dart';
import '../settings/settings_controller.dart';
import '../shared/app_theme.dart';
import '../shared/route_names.dart';
import 'print_preview_card.dart';
import 'printing_dialog.dart';
import 'qr_download_page.dart';

/// Theme choice, live print preview (with drag/pinch alignment), copy count,
/// and the print/QR/finish actions, all on one screen.
class ThemeEffectsPage extends StatefulWidget {
  const ThemeEffectsPage({
    required this.settings,
    required this.printer,
    required this.photos,
    super.key,
  });

  final SettingsController settings;
  final BluetoothPrinterController printer;
  final List<XFile> photos;

  @override
  State<ThemeEffectsPage> createState() => _ThemeEffectsPageState();
}

class _ThemeEffectsPageState extends State<ThemeEffectsPage> {
  // Match the verified Manual Print Test configuration for the RP30SG.
  static const _rp30sgPaperWidthMm = 80;
  static const _rp30sgDotWidth = 576;

  /// [defaultTheme] (the plain strip) is offered for every layout. Windowed
  /// templates (Onepiece, Filmstrip, ...) have a fixed number of photo
  /// windows, so they're only added on top when the shot count matches.
  late final List<String> _themeOptions = [
    defaultTheme,
    for (final entry in windowedTemplates.entries)
      if (entry.value.shotCount == widget.photos.length) entry.key,
  ];

  late String _theme = _themeOptions.first;
  late List<PhotoTransform> _photoTransforms =
      identityTransforms(widget.photos.length);
  int _copies = 1;
  final _previewKey = GlobalKey();
  bool _printing = false;

  void _select(String value) {
    setState(() {
      _theme = value;
      // A different template has different photo windows, so a saved
      // pan/zoom no longer lines up — reset it.
      _photoTransforms = identityTransforms(widget.photos.length);
    });
  }

  Future<void> _print() async {
    if (!widget.printer.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('No printer connected. Please ask venue staff for help.'),
        ),
      );
      return;
    }

    setState(() => _printing = true);
    try {
      // Render the guest composition well above the 576-dot printer width.
      // This captures the original camera photos and template artwork at
      // 1,300 px wide, then downsamples once for the print head.
      final captured = await capturePng(_previewKey, pixelRatio: 5);
      // Match Manual Print Test exactly after capture: resize to 576 dots
      // and Floyd-Steinberg dither. +20 is a baseline lightening (prints
      // were coming out darker than expected at the neutral 100%); the
      // owner's Print brightness setting (Settings → Print layout) adjusts
      // further from that baseline, not from neutral.
      final processed = await widget.printer.prepareImageForPrint(
        captured,
        paperWidthMm: _rp30sgPaperWidthMm,
        dotWidthOverride: _rp30sgDotWidth,
        contrastPercent: 100,
        brightnessPercent: 120 + widget.settings.value.brightness,
      );
      if (!mounted) return;

      await showPrintingDialog(
        context,
        printer: widget.printer,
        imageBytes: processed,
        copies: _copies,
        paperWidthMm: _rp30sgPaperWidthMm,
        printerName: widget.settings.value.printerName,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not prepare the print: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  /// Shows the exact processed (resized + contrast + dithered) image that
  /// will be sent to the printer, so what comes out on paper can be
  /// compared against what the pipeline produced.
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Choose a theme')),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('THEMES',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _themeOptions
                            .map((option) => _ThemeButton(
                                  label: option,
                                  selected: option == _theme,
                                  onTap: () => _select(option),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 300),
                          child: RepaintBoundary(
                            key: _previewKey,
                            child: PrintPreviewCard(
                              settings: widget.settings,
                              photos: widget.photos,
                              themeName: _theme,
                              photoTransforms: _photoTransforms,
                              onTransformsChanged: (next) =>
                                  setState(() => _photoTransforms = next),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text('Drag to reposition · Pinch to zoom',
                            style: Theme.of(context).textTheme.labelSmall),
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton.filledTonal(
                              onPressed: _copies > 1
                                  ? () => setState(() => _copies--)
                                  : null,
                              icon: const Icon(Icons.remove_rounded),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 28),
                              child: Text('$_copies',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall
                                      ?.copyWith(fontSize: 40)),
                            ),
                            IconButton.filledTonal(
                              onPressed: _copies < 10
                                  ? () => setState(() => _copies++)
                                  : null,
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: Text('copies',
                            style: Theme.of(context).textTheme.bodyMedium),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _printing ? null : _print,
                        icon: const Icon(Icons.print_rounded),
                        label: Text(
                            'PRINT $_copies ${_copies == 1 ? 'COPY' : 'COPIES'}'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            settings: const RouteSettings(
                                name: GuestRoutes.qrDownload),
                            builder: (_) => QrDownloadPage(
                              settings: widget.settings,
                              photos: widget.photos,
                              themeName: _theme,
                              photoTransforms: _photoTransforms,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.qr_code_rounded),
                        label: const Text('SHOW QR CODE'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context)
                            .popUntil((route) => route.isFirst),
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('FINISH'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _ThemeButton extends StatelessWidget {
  const _ThemeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
        label: Text(label.toUpperCase()),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: selected ? Colors.white : AppColors.secondaryDark,
        ),
        backgroundColor: Colors.white,
        selectedColor: AppColors.secondaryDark,
        side: BorderSide(
          color: selected ? AppColors.secondaryDark : Colors.black12,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      );
}
