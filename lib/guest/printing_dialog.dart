import 'package:flutter/material.dart';

import '../shared/app_theme.dart';

/// Simulates a print job as a modal dialog on top of the copies screen.
/// There is no real printer integration yet — that's Milestone 3.
Future<void> showPrintingDialog(BuildContext context, {required int copies}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => _PrintingDialog(copies: copies),
  );
}

class _PrintingDialog extends StatefulWidget {
  const _PrintingDialog({required this.copies});

  final int copies;

  @override
  State<_PrintingDialog> createState() => _PrintingDialogState();
}

class _PrintingDialogState extends State<_PrintingDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..addStatusListener(_onStatusChanged);

  int _copiesDone = 0;
  bool _cancelled = false;

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status != AnimationStatus.completed || _cancelled) {
      return;
    }
    setState(() => _copiesDone++);
    if (_copiesDone >= widget.copies) {
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted) Navigator.of(context).pop();
      });
      return;
    }
    _controller.forward(from: 0);
  }

  void _cancel() {
    _cancelled = true;
    _controller.stop();
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = _copiesDone >= widget.copies;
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
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => CircularProgressIndicator(
                      value: done ? 1 : _controller.value,
                      strokeWidth: 8,
                      backgroundColor: const Color(0xffe2e8f0),
                      valueColor:
                          const AlwaysStoppedAnimation(AppColors.primaryPink),
                    ),
                  ),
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
              done ? 'Done printing!' : 'Printing...',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              done
                  ? 'Enjoy your photo strip!'
                  : "Please don't turn off the printer",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.print_rounded,
                    size: 18, color: AppColors.success),
                const SizedBox(width: 8),
                Text('Connected to RP80 Printer',
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: AppColors.success)),
              ],
            ),
            const SizedBox(height: 20),
            if (!done)
              OutlinedButton(
                onPressed: _cancel,
                child: const Text('CANCEL'),
              ),
          ],
        ),
      ),
    );
  }
}
