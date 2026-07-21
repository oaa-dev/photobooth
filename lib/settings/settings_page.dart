import 'package:flutter/material.dart';

import '../models/booth_settings.dart';
import '../printing/bluetooth_printer_controller.dart';
import '../shared/app_theme.dart';
import 'home_page.dart';
import 'printer_setup_page.dart';
import 'session_page.dart';
import 'settings_controller.dart';

/// Owner-only shell (reached via the landing page's hidden icon + PIN gate):
/// a persistent bottom nav bar switches between Home, Sessions, Printers,
/// and Settings without losing each screen's state — they're kept alive in
/// an [IndexedStack] rather than pushed as separate routes. "Exit" pops back
/// out to the guest-facing landing page.
class SettingsPage extends StatefulWidget {
  const SettingsPage(
      {required this.settings, required this.printer, super.key});

  final SettingsController settings;
  final BluetoothPrinterController printer;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _pin;
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    _pin = TextEditingController(text: widget.settings.value.adminPin);
  }

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _update(BoothSettings next) => widget.settings.update(next);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: widget.settings,
        builder: (context, _) => _buildScaffold(context),
      );

  Widget _buildScaffold(BuildContext context) {
    final value = widget.settings.value;
    return Scaffold(
      body: IndexedStack(
        index: _navIndex,
        children: [
          HomePage(settings: widget.settings),
          SessionPage(printer: widget.printer),
          PrinterSetupPage(settings: widget.settings, printer: widget.printer),
          _settingsBody(context, value),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (index) {
          if (index == 4) {
            Navigator.of(context).popUntil((route) => route.isFirst);
            return;
          }
          setState(() => _navIndex = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.photo_library_outlined), label: 'Sessions'),
          NavigationDestination(
              icon: Icon(Icons.print_outlined), label: 'Printers'),
          NavigationDestination(
              icon: Icon(Icons.settings_rounded), label: 'Settings'),
          NavigationDestination(icon: Icon(Icons.logout_rounded), label: 'Exit'),
        ],
      ),
    );
  }

  Widget _settingsBody(BuildContext context, BoothSettings value) => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.settings_rounded),
              SizedBox(width: 10),
              Text('Settings'),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _Section(
              title: 'Print layout',
              children: [
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 58, label: Text('58 mm')),
                    ButtonSegment(value: 80, label: Text('80 mm')),
                  ],
                  selected: {value.paperWidth},
                  onSelectionChanged: (selection) =>
                      _update(value.copyWith(paperWidth: selection.first)),
                ),
                const SizedBox(height: 16),
                Text('Print brightness: ${value.brightness}',
                    style: Theme.of(context).textTheme.labelSmall),
                Text(
                  'Lightens or darkens every print — turn this up if prints '
                  'are coming out too dark.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.secondaryGray),
                ),
                Slider(
                  value: value.brightness.toDouble(),
                  min: -50,
                  max: 50,
                  divisions: 20,
                  label: '${value.brightness}',
                  onChanged: (number) =>
                      _update(value.copyWith(brightness: number.round())),
                ),
              ],
            ),
            _Section(
              title: 'Kiosk & inactivity',
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Kiosk mode'),
                  subtitle: const Text('Keep guests in the booth experience.'),
                  value: value.kioskMode,
                  onChanged: (enabled) =>
                      _update(value.copyWith(kioskMode: enabled)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Return to landing after inactivity'),
                  value: value.sessionTimeoutEnabled,
                  onChanged: (enabled) => _update(
                      value.copyWith(sessionTimeoutEnabled: enabled)),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                      'Inactivity timeout: ${value.sessionTimeoutSeconds}s'),
                ),
                Slider(
                  value: value.sessionTimeoutSeconds.toDouble(),
                  min: 15,
                  max: 180,
                  divisions: 33,
                  label: '${value.sessionTimeoutSeconds}s',
                  onChanged: value.sessionTimeoutEnabled
                      ? (number) => _update(value.copyWith(
                          sessionTimeoutSeconds: number.round()))
                      : null,
                ),
              ],
            ),
            _Section(
              title: 'Security',
              children: [
                TextField(
                  controller: _pin,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 8,
                  decoration: const InputDecoration(labelText: 'Owner PIN'),
                  onChanged: (text) {
                    if (text.length >= 4) {
                      _update(value.copyWith(adminPin: text));
                    }
                  },
                ),
              ],
            ),
            _Section(
              title: 'About this app',
              children: [
                Text(
                  'A tablet-first photo booth application. Guests take one or '
                  'more photos, apply a branded template, print the result, '
                  'and optionally scan a QR code to download the digital copy.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.info_outline_rounded,
                      color: AppColors.secondaryGray),
                  title: Text('Version'),
                  trailing: Text('0.1.0'),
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
