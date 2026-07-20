import 'package:flutter/material.dart';

/// Colors and type scale lifted from the "Photobooth App — Tablet Design"
/// reference. Keep every screen sourcing color/spacing from here instead of
/// hardcoding hex values, so a future palette tweak stays a one-file change.
class AppColors {
  AppColors._();

  static const primaryPurple = Color(0xff6a4cff);
  static const primaryPink = Color(0xffff4da6);
  static const secondaryDark = Color(0xff1a1a2e);
  static const secondaryGray = Color(0xff64748b);
  static const backgroundLight = Color(0xfff8fafc);
  static const backgroundCard = Color(0xffffffff);
  static const success = Color(0xff22c55e);
  static const warning = Color(0xfff59e0b);
  static const error = Color(0xffef4444);

  static const landingGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xfffdf2f8), Color(0xfffce7f3), Color(0xffede9fe)],
  );

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryPurple, primaryPink],
  );
}

class AppRadius {
  AppRadius._();

  static const card = 24.0;
  static const control = 16.0;
  static const pill = 100.0;
}

/// Builds the app's [ThemeData] for [fontFamily], one of the curated,
/// offline-bundled families declared in `pubspec.yaml`'s `fonts:` block
/// (see `kAvailableFontFamilies`) — deliberately not `google_fonts`'
/// runtime-fetch API, since this kiosk app can't rely on the device always
/// having internet.
ThemeData buildAppTheme({String fontFamily = 'Poppins'}) {
  TextStyle font({double? fontSize, FontWeight? fontWeight, Color? color}) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryPurple,
      primary: AppColors.primaryPurple,
      secondary: AppColors.primaryPink,
      error: AppColors.error,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: AppColors.backgroundLight,
  );

  final textTheme = base.textTheme.apply(fontFamily: fontFamily).copyWith(
    displaySmall: font(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: AppColors.secondaryDark,
    ),
    headlineSmall: font(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: AppColors.secondaryDark,
    ),
    titleLarge: font(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: AppColors.secondaryDark,
    ),
    bodyLarge: font(
      fontSize: 14,
      color: AppColors.secondaryDark,
    ),
    bodyMedium: font(
      fontSize: 14,
      color: AppColors.secondaryGray,
    ),
    labelSmall: font(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: AppColors.secondaryGray,
    ),
  );

  return base.copyWith(
    textTheme: textTheme,
    cardTheme: CardThemeData(
      color: AppColors.backgroundCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.backgroundCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        borderSide: const BorderSide(color: Color(0xffe2e8f0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        borderSide: const BorderSide(color: Color(0xffe2e8f0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        borderSide: const BorderSide(color: AppColors.primaryPurple, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.secondaryDark,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(56),
        textStyle: font(fontSize: 16, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.secondaryDark,
        side: const BorderSide(color: Color(0xffe2e8f0)),
        minimumSize: const Size.fromHeight(56),
        textStyle: font(fontSize: 16, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.secondaryGray,
        textStyle: font(fontWeight: FontWeight.w600),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AppColors.primaryPurple,
        selectedForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.primaryPink
            : Colors.white,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.primaryPink.withValues(alpha: .5)
            : const Color(0xffe2e8f0),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primaryPink,
    ),
  );
}
