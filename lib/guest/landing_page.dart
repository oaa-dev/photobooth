import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../printing/bluetooth_printer_controller.dart';
import '../settings/pin_gate_page.dart';
import '../settings/settings_controller.dart';
import '../settings/settings_page.dart';
import '../shared/app_theme.dart';
import '../shared/route_names.dart';
import 'choose_layout_page.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({required this.settings, required this.printer, super.key});

  final SettingsController settings;
  final BluetoothPrinterController printer;

  IconData get _logoIcon => switch (settings.value.logoStyle) {
        'camera' => Icons.camera_alt_rounded,
        'star' => Icons.star_rounded,
        _ => Icons.favorite_rounded,
      };

  void _startSession(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute(
          settings: const RouteSettings(name: GuestRoutes.chooseLayout),
          builder: (_) =>
              ChooseLayoutPage(settings: settings, printer: printer),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _startSession(context),
          child: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/landing_background.png'),
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: IconButton.filledTonal(
                        tooltip: 'Owner settings',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.secondaryDark,
                        ),
                        onPressed: () async {
                          final unlocked =
                              await Navigator.of(context).push<bool>(
                            MaterialPageRoute(
                              settings: const RouteSettings(
                                  name: GuestRoutes.pinGate),
                              builder: (_) => PinGatePage(settings: settings),
                            ),
                          );
                          if (unlocked == true && context.mounted) {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                settings: const RouteSettings(
                                    name: GuestRoutes.settings),
                                builder: (_) => SettingsPage(
                                    settings: settings, printer: printer),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.settings_outlined),
                      ),
                    ),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: const BoxDecoration(
                                gradient: AppColors.heroGradient,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(_logoIcon,
                                  size: 56, color: Colors.white),
                            ),
                            const SizedBox(height: 28),
                            Text(
                              'Strike a pose,\ncreate a memory!',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall
                                  ?.copyWith(height: 1.2),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Take photos. Get prints. Scan. Download.\nKeep it forever.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 36),
                            Icon(
                              Icons.touch_app_rounded,
                              size: 32,
                              color: AppColors.primaryPurple,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap to Start',
                              style: GoogleFonts.pacifico(
                                fontSize: 30,
                                color: AppColors.primaryPurple,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Text(
                        settings.value.businessName,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
