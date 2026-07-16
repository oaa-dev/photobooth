import 'package:flutter/material.dart';

import '../models/booth_settings.dart';
import 'settings_controller.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({required this.settings, super.key});

  final SettingsController settings;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _businessName;
  late final TextEditingController _header;
  late final TextEditingController _footer;
  late final TextEditingController _pin;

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
    _businessName.dispose();
    _header.dispose();
    _footer.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _update(BoothSettings next) => widget.settings.update(next);

  @override
  Widget build(BuildContext context) {
    final value = widget.settings.value;
    return Scaffold(
      appBar: AppBar(title: const Text('Owner settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _Section(
            title: 'Branding',
            children: [
              TextField(
                controller: _businessName,
                decoration: const InputDecoration(labelText: 'Booth name'),
                onChanged: (text) =>
                    _update(value.copyWith(businessName: text)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _header,
                decoration: const InputDecoration(labelText: 'Print header'),
                onChanged: (text) => _update(value.copyWith(headerText: text)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _footer,
                decoration: const InputDecoration(labelText: 'Print footer'),
                onChanged: (text) => _update(value.copyWith(footerText: text)),
              ),
              const SizedBox(height: 16),
              Text('Landing logo',
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                      value: 'spark',
                      icon: Icon(Icons.auto_awesome_rounded),
                      label: Text('Spark')),
                  ButtonSegment(
                      value: 'camera',
                      icon: Icon(Icons.camera_alt_rounded),
                      label: Text('Camera')),
                  ButtonSegment(
                      value: 'star',
                      icon: Icon(Icons.star_rounded),
                      label: Text('Star')),
                ],
                selected: {value.logoStyle},
                onSelectionChanged: (selection) =>
                    _update(value.copyWith(logoStyle: selection.first)),
              ),
            ],
          ),
          _Section(
            title: 'Guest session',
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Photos taken per session: ${value.captureCount}'),
                subtitle: const Text(
                    'Guests select their best photos after capture.'),
              ),
              Slider(
                value: value.captureCount.toDouble(),
                min: 4,
                max: 20,
                divisions: 16,
                label: '${value.captureCount}',
                onChanged: (count) =>
                    _update(value.copyWith(captureCount: count.round())),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Kiosk mode'),
                subtitle: const Text('Keep guests in the booth experience.'),
                value: value.kioskMode,
                onChanged: (enabled) =>
                    _update(value.copyWith(kioskMode: enabled)),
              ),
            ],
          ),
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
              const SizedBox(height: 12),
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
      ),
    );
  }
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
