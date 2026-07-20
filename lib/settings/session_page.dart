import 'package:flutter/material.dart';

import '../printing/bluetooth_printer_controller.dart';
import 'print_test_page.dart';

/// Owner-only screen (bottom-nav "Sessions" destination) for session-related
/// tools — currently just the manual print test harness.
class SessionPage extends StatelessWidget {
  const SessionPage({required this.printer, super.key});

  final BluetoothPrinterController printer;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.photo_library_rounded),
              SizedBox(width: 10),
              Text('Sessions'),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _Section(
              title: 'Manual print test',
              children: [
                Text(
                  'A standalone page for pairing a printer and printing a '
                  'fixed test image directly, bypassing the guest theme/copies '
                  'flow — for debugging print quality issues in isolation.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PrintTestPage(printer: printer),
                      ),
                    ),
                    icon: const Icon(Icons.science_rounded),
                    label: const Text('OPEN MANUAL PRINT TEST'),
                  ),
                ),
              ],
            ),
          ],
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
