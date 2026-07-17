import 'package:flutter/material.dart';

import '../models/booth_settings.dart';
import '../shared/app_theme.dart';
import 'settings_controller.dart';

const _printSpeeds = ['Slow', 'Normal', 'Fast'];

class SettingsPage extends StatefulWidget {
  const SettingsPage({required this.settings, super.key});

  final SettingsController settings;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController =
      TabController(length: 5, vsync: this);
  late final TextEditingController _businessName;
  late final TextEditingController _header;
  late final TextEditingController _footer;
  late final TextEditingController _pin;
  int _navIndex = 3;

  @override
  void initState() {
    super.initState();
    final value = widget.settings.value;
    _businessName = TextEditingController(text: value.businessName);
    _header = TextEditingController(text: value.headerText);
    _footer = TextEditingController(text: value.footerText);
    _pin = TextEditingController(text: value.adminPin);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _businessName.dispose();
    _header.dispose();
    _footer.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _update(BoothSettings next) => widget.settings.update(next);

  void _comingSoon() => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Coming soon — the owner dashboard arrives in a later milestone.')),
      );

  @override
  Widget build(BuildContext context) {
    final value = widget.settings.value;
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(12),
          child: Icon(Icons.lock_rounded),
        ),
        title: const Text('Settings'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings saved.')),
              ),
              child: const Text('SAVE'),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'General'),
            Tab(text: 'Camera'),
            Tab(text: 'Printing'),
            Tab(text: 'Service'),
            Tab(text: 'About'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _generalTab(value),
          _cameraTab(value),
          _printingTab(value),
          _serviceTab(value),
          const _AboutTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (index) {
          setState(() => _navIndex = index);
          if (index != 3) _comingSoon();
        },
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.photo_library_outlined), label: 'Sessions'),
          NavigationDestination(
              icon: Icon(Icons.print_outlined), label: 'Printers'),
          NavigationDestination(
              icon: Icon(Icons.settings_rounded), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _generalTab(BoothSettings value) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _Section(
            title: 'Branding',
            children: [
              Row(
                children: [
                  Text('Landing logo',
                      style: Theme.of(context).textTheme.labelSmall),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: () {
                      const styles = ['spark', 'camera', 'star'];
                      final next = styles[
                          (styles.indexOf(value.logoStyle) + 1) %
                              styles.length];
                      _update(value.copyWith(logoStyle: next));
                    },
                    child: const Text('CHANGE'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _businessName,
                decoration: const InputDecoration(labelText: 'Booth name'),
                onChanged: (text) =>
                    _update(value.copyWith(businessName: text)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _header,
                decoration: const InputDecoration(labelText: 'Header text'),
                onChanged: (text) => _update(value.copyWith(headerText: text)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _footer,
                decoration: const InputDecoration(labelText: 'Footer text'),
                onChanged: (text) => _update(value.copyWith(footerText: text)),
              ),
            ],
          ),
        ],
      );

  Widget _cameraTab(BoothSettings value) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _Section(
            title: 'Guest session',
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Camera countdown & effects'),
                subtitle: const Text(
                    '3-second countdown, flash, and shutter sound.'),
                value: value.cameraEffectsEnabled,
                onChanged: (enabled) =>
                    _update(value.copyWith(cameraEffectsEnabled: enabled)),
              ),
            ],
          ),
          _Section(
            title: 'Image treatment',
            children: [
              ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Brightness: ${value.brightness}')),
              Slider(
                  value: value.brightness.toDouble(),
                  min: -50,
                  max: 50,
                  divisions: 20,
                  onChanged: (number) =>
                      _update(value.copyWith(brightness: number.round()))),
              ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Contrast: ${value.contrast}')),
              Slider(
                  value: value.contrast.toDouble(),
                  min: -50,
                  max: 50,
                  divisions: 20,
                  onChanged: (number) =>
                      _update(value.copyWith(contrast: number.round()))),
            ],
          ),
        ],
      );

  Widget _printingTab(BoothSettings value) => ListView(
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
              SegmentedButton<int>(
                segments: [
                  for (var i = 0; i < _printSpeeds.length; i++)
                    ButtonSegment(value: i + 1, label: Text(_printSpeeds[i])),
                ],
                selected: {value.printSpeed},
                onSelectionChanged: (selection) =>
                    _update(value.copyWith(printSpeed: selection.first)),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show date'),
                  value: value.showDate,
                  onChanged: (enabled) =>
                      _update(value.copyWith(showDate: enabled))),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show QR code'),
                  value: value.showQrCode,
                  onChanged: (enabled) =>
                      _update(value.copyWith(showQrCode: enabled))),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show image border'),
                  value: value.showBorder,
                  onChanged: (enabled) =>
                      _update(value.copyWith(showBorder: enabled))),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Save final image to gallery'),
                  value: value.saveToGallery,
                  onChanged: (enabled) =>
                      _update(value.copyWith(saveToGallery: enabled))),
            ],
          ),
        ],
      );

  Widget _serviceTab(BoothSettings value) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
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
                onChanged: (enabled) =>
                    _update(value.copyWith(sessionTimeoutEnabled: enabled)),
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
                    ? (number) => _update(
                        value.copyWith(sessionTimeoutSeconds: number.round()))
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
                  if (text.length >= 4) _update(value.copyWith(adminPin: text));
                },
              ),
            ],
          ),
        ],
      );
}

class _AboutTab extends StatelessWidget {
  const _AboutTab();

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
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
