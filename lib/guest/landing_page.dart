import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/booth_settings.dart';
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
            decoration: BoxDecoration(
              image: DecorationImage(
                image: settings.value.landingBackgroundPath == null
                    ? const AssetImage(
                        'assets/images/landing_background.png')
                    : FileImage(File(settings.value.landingBackgroundPath!))
                        as ImageProvider,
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
                            if (settings.value.heroImagePath == null) ...[
                              Container(
                                width: 160,
                                height: 160,
                                decoration: const BoxDecoration(
                                  gradient: AppColors.heroGradient,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                    logoStyleIcon(settings.value.logoStyle),
                                    size: 74, color: Colors.white),
                              ),
                              const SizedBox(height: 28),
                              Text(
                                settings.value.landingHeadline.isEmpty
                                    ? 'Strike a pose,\ncreate a memory!'
                                    : settings.value.landingHeadline,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .displaySmall
                                    ?.copyWith(height: 1.2),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                settings.value.landingSubtext.isEmpty
                                    ? 'Take photos. Get prints. Scan. Download.\nKeep it forever.'
                                    : settings.value.landingSubtext,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontSize: 16),
                              ),
                            ] else
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 260),
                                child: ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.card),
                                  child: AspectRatio(
                                    aspectRatio: 3 / 4,
                                    child: Image.file(
                                      File(settings.value.heroImagePath!),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 56),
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
