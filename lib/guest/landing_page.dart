import 'package:flutter/material.dart';

import '../settings/pin_gate_page.dart';
import '../settings/settings_controller.dart';
import '../settings/settings_page.dart';
import 'session_setup_page.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({required this.settings, super.key});

  final SettingsController settings;

  IconData get _logoIcon => switch (settings.value.logoStyle) {
        'camera' => Icons.camera_alt_rounded,
        'star' => Icons.star_rounded,
        _ => Icons.auto_awesome_rounded,
      };

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff3b0764), Color(0xff7c3aed), Color(0xffec4899)],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: IconButton.filledTonal(
                      tooltip: 'Owner settings',
                      onPressed: () async {
                        final unlocked = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => PinGatePage(settings: settings),
                          ),
                        );
                        if (unlocked == true && context.mounted) {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SettingsPage(settings: settings),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.settings_rounded),
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 116,
                            height: 116,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .18),
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white30, width: 2),
                            ),
                            child:
                                Icon(_logoIcon, size: 64, color: Colors.white),
                          ),
                          const SizedBox(height: 26),
                          Text(
                            settings.value.businessName,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Strike a pose. Make a memory.\nTake home your moment.',
                            textAlign: TextAlign.center,
                            style:
                                TextStyle(color: Colors.white70, fontSize: 18),
                          ),
                          const SizedBox(height: 36),
                          SizedBox(
                            width: double.infinity,
                            height: 64,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xff5b21b6),
                                textStyle: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      SessionSetupPage(settings: settings),
                                ),
                              ),
                              icon: const Icon(Icons.camera_alt_rounded),
                              label: const Text('START PHOTO SESSION'),
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Photos are available by QR download for 24 hours.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white60),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
