import 'dart:async';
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
  static const _expiry = Duration(hours: 24);

  late final String _token = _randomToken();
  late final DateTime _expiresAt = DateTime.now().add(_expiry);
  late Duration _remaining = _expiry;
  Timer? _timer;

  String _randomToken() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return List.generate(8, (_) => chars[random.nextInt(chars.length)]).join();
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final remaining = _expiresAt.difference(DateTime.now());
      setState(
          () => _remaining = remaining.isNegative ? Duration.zero : remaining);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _countdownLabel {
    final hours = _remaining.inHours;
    final minutes = _remaining.inMinutes % 60;
    final seconds = _remaining.inSeconds % 60;
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m '
        '${seconds.toString().padLeft(2, '0')}s';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Your photo is ready')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Your photo is ready!',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text(
                      'Thanks for visiting our booth.\nScan or download your photo.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 180),
                      child: PrintPreviewCard(
                        settings: widget.settings,
                        photos: widget.photos,
                        themeName: widget.themeName,
                        photoTransforms: widget.photoTransforms,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        boxShadow: const [
                          BoxShadow(
                              color: Colors.black12,
                              blurRadius: 12,
                              offset: Offset(0, 4)),
                        ],
                      ),
                      child: QrImageView(
                        data: 'https://yourbooth.example/d/$_token',
                        size: 96,
                        gapless: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'This link will expire in $_countdownLabel',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: AppColors.secondaryGray),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () =>
                            ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'QR downloads will be enabled once the private cloud service is connected.'),
                          ),
                        ),
                        icon: const Icon(Icons.download_rounded),
                        label: const Text('DOWNLOAD PHOTO'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
