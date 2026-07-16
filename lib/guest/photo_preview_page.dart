import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../settings/settings_controller.dart';

class PhotoPreviewPage extends StatefulWidget {
  const PhotoPreviewPage({
    required this.settings,
    required this.photos,
    required this.themeName,
    super.key,
  });

  final SettingsController settings;
  final List<XFile> photos;
  final String themeName;

  @override
  State<PhotoPreviewPage> createState() => _PhotoPreviewPageState();
}

class _PhotoPreviewPageState extends State<PhotoPreviewPage> {
  int _copies = 1;

  Color get _accent => switch (widget.themeName) {
        'Party' => const Color(0xffec4899),
        'Lavender' => const Color(0xff8b5cf6),
        'Midnight' => const Color(0xff172554),
        _ => Colors.black87,
      };

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings.value;
    return Scaffold(
      appBar: AppBar(title: const Text('Your print preview')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 350),
                child: AspectRatio(
                  aspectRatio: .57,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: settings.showBorder
                          ? Border.all(color: _accent, width: 10)
                          : null,
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black26,
                            blurRadius: 14,
                            offset: Offset(0, 5))
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Text(settings.headerText,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: _accent, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 8),
                          ...widget.photos.map((photo) => Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Image.file(File(photo.path),
                                      width: double.infinity,
                                      fit: BoxFit.cover),
                                ),
                              )),
                          Text(settings.footerText,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 10)),
                          if (settings.showDate)
                            Text(
                                DateTime.now()
                                    .toLocal()
                                    .toString()
                                    .substring(0, 10),
                                style: const TextStyle(fontSize: 8)),
                          if (settings.showQrCode)
                            const Padding(
                              padding: EdgeInsets.only(top: 5),
                              child: Icon(Icons.qr_code_2_rounded, size: 26),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Print copies: $_copies',
                style: Theme.of(context).textTheme.titleMedium),
            Slider(
              value: _copies.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              label: '$_copies',
              onChanged: (value) => setState(() => _copies = value.round()),
            ),
            FilledButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Bluetooth printing is the next milestone.')),
              ),
              icon: const Icon(Icons.print_rounded),
              label: Text('PRINT $_copies ${_copies == 1 ? 'COPY' : 'COPIES'}'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text(
                        'QR downloads will be added with the private cloud service.')),
              ),
              icon: const Icon(Icons.qr_code_rounded),
              label: const Text('SHOW DOWNLOAD QR CODE'),
            ),
            const SizedBox(height: 10),
            TextButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: const Text('FINISH')),
          ],
        ),
      ),
    );
  }
}
