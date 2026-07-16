import 'package:flutter/material.dart';

import 'settings_controller.dart';

class PinGatePage extends StatefulWidget {
  const PinGatePage({required this.settings, super.key});

  final SettingsController settings;

  @override
  State<PinGatePage> createState() => _PinGatePageState();
}

class _PinGatePageState extends State<PinGatePage> {
  final _controller = TextEditingController();
  bool _incorrect = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _unlock() {
    if (_controller.text == widget.settings.value.adminPin) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _incorrect = true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Owner access')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.lock_rounded,
                      size: 58, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 20),
                  Text('Enter owner PIN',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  const Text('Settings are kept private from guests.',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _controller,
                    autofocus: true,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 8,
                    onSubmitted: (_) => _unlock(),
                    decoration: InputDecoration(
                      labelText: 'PIN',
                      errorText: _incorrect ? 'That PIN is not correct.' : null,
                    ),
                  ),
                  FilledButton(
                      onPressed: _unlock, child: const Text('UNLOCK SETTINGS')),
                ],
              ),
            ),
          ),
        ),
      );
}
