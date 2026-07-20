import 'package:flutter/material.dart';

import '../models/booth_settings.dart';
import 'settings_controller.dart';

/// Owner-only landing screen (bottom-nav "Home" destination): booth
/// branding. Printer pairing and print layout live on their own nav
/// destinations.
class HomePage extends StatefulWidget {
  const HomePage({required this.settings, super.key});

  final SettingsController settings;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final TextEditingController _businessName;
  late final TextEditingController _header;
  late final TextEditingController _footer;

  @override
  void initState() {
    super.initState();
    final value = widget.settings.value;
    _businessName = TextEditingController(text: value.businessName);
    _header = TextEditingController(text: value.headerText);
    _footer = TextEditingController(text: value.footerText);
  }

  @override
  void dispose() {
    _businessName.dispose();
    _header.dispose();
    _footer.dispose();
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
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.home_rounded),
            SizedBox(width: 10),
            Text('Home'),
          ],
        ),
      ),
      body: ListView(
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
                  IntrinsicWidth(
                    child: OutlinedButton(
                      onPressed: () {
                        const styles = ['spark', 'camera', 'star'];
                        final next = styles[
                            (styles.indexOf(value.logoStyle) + 1) %
                                styles.length];
                        _update(value.copyWith(logoStyle: next));
                      },
                      child: const Text('CHANGE'),
                    ),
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
