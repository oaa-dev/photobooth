import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../settings/settings_controller.dart';
import '../shared/app_theme.dart';
import 'print_preview_card.dart';

/// Shows what the guest's download link/page would look like. There is no
/// real upload/QR-download backend yet (that's Milestone 4, Supabase-backed),
/// so this encodes a placeholder token purely to demonstrate the design.
class QrDownloadPage extends StatefulWidget {
  const QrDownloadPage({
    required this.settings,
    required this.photos,
    required this.themeName,
    required this.photoTransforms,
    super.key,
  });

  final SettingsController settings;
  final List<XFile> photos;
  final String themeName;
  final List<PhotoTransform> photoTransforms;

  @override
  State<QrDownloadPage> createState() => _QrDownloadPageState();
}

class _QrDownloadPageState extends State<QrDownloadPage> {
  late final String _token = _randomToken();

  String _randomToken() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return List.generate(8, (_) => chars[random.nextInt(chars.length)]).join();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Your photo is ready')),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 36),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Your photo is ready!',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(
                          'Thanks for visiting our booth. Scan the code below '
                          'to download your photo.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(AppRadius.control),
                            border: Border.all(color: Colors.black12),
                            boxShadow: const [
                              BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 16,
                                  offset: Offset(0, 6)),
                            ],
                          ),
                          child: QrImageView(
                            data: 'https://yourbooth.example/d/$_token',
                            size: 180,
                            gapless: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Available for the next 24 hours.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: AppColors.secondaryGray),
                        ),
                        const SizedBox(height: 32),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 300),
                          child: PrintPreviewCard(
                            settings: widget.settings,
                            photos: widget.photos,
                            themeName: widget.themeName,
                            photoTransforms: widget.photoTransforms,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
