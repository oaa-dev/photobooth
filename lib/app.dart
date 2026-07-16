import 'package:flutter/material.dart';

import 'guest/landing_page.dart';
import 'settings/settings_controller.dart';

class PhotoboothApp extends StatelessWidget {
  const PhotoboothApp({required this.settings, super.key});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: settings,
        builder: (context, _) => MaterialApp(
          title: settings.value.businessName,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xff7c3aed),
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xfffaf8ff),
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(),
            ),
          ),
          home: LandingPage(settings: settings),
        ),
      );
}
