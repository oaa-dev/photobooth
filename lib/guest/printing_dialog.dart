import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../printing/bluetooth_printer_controller.dart';
import '../shared/app_theme.dart';

/// Sends [imageBytes] — the *processed* print image from
/// `BluetoothPrinterController.prepareImageForPrint` (already resized and
/// dithered) — to the paired Bluetooth printer, [copies] times, showing
/// live progress as a modal dialog on top of the theme/copies screen.
Future<void> showPrintingDialog(
  BuildContext context, {
  required BluetoothPrinterController printer,
  required Uint8List imageBytes,
  required int copies,
  required int paperWidthMm,
  String? printerName,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => _PrintingDialog(
      printer: printer,
      imageBytes: imageBytes,
      copies: copies,
      paperWidthMm: paperWidthMm,
      printerName: printerName,
    ),
  );
}

class _PrintingDialog extends StatefulWidget {
  const _PrintingDialog({
    required this.printer,
    required this.imageBytes,
    required this.copies,
    required this.paperWidthMm,
    required this.printerName,
  });

  final BluetoothPrinterController printer;
  final Uint8List imageBytes;
  final int copies;
  final int paperWidthMm;
  final String? printerName;

  @override
  State<_PrintingDialog> createState() => _PrintingDialogState();
}

class _PrintingDialogState extends State<_PrintingDialog> {
  int _copiesDone = 0;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _print();
  }

  Future<void> _print() async {
    setState(() {
      _error = null;
      _copiesDone = 0;
    });
    try {
      await widget.printer.printImage(
        widget.imageBytes,
        copies: widget.copies,
        paperWidthMm: widget.paperWidthMm,
        onCopyPrinted: (copiesDone) {
          if (mounted) setState(() => _copiesDone = copiesDone);
        },
      );
      if (!mounted) return;
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _copiesDone >= widget.copies && _error == null;
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 160,
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: _error != null ? 0 : _copiesDone / widget.copies,
                    strokeWidth: 8,
                    backgroundColor: const Color(0xffe2e8f0),
                    valueColor: AlwaysStoppedAnimation(
                      _error != null ? AppColors.error : AppColors.primaryPink,
                    ),
                  ),
                  if (_error != null)
                    const Icon(Icons.error_outline_rounded,
                        size: 48, color: AppColors.error)
                  else
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${done ? widget.copies : _copiesDone + 1}',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(fontSize: 32)),
                        Text('/ ${widget.copies}',
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _error != null
                  ? 'Printing failed'
                  : done
                      ? 'Done printing!'
                      : 'Printing...',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              _error != null
                  ? '$_error'
                  : done
                      ? 'Enjoy your photo strip!'
                      : "Please don't turn off the printer",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            if (_error == null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.print_rounded,
                      size: 18, color: AppColors.success),
                  const SizedBox(width: 8),
                  Text('Connected to ${widget.printerName ?? 'printer'}',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: AppColors.success)),
                ],
              ),
            if (_error != null) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('CLOSE'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _print,
                    child: const Text('RETRY'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
