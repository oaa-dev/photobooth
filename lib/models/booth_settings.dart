import 'package:flutter/material.dart';

/// Google Fonts family names the owner can pick for the whole app's type
/// scale, curated for a kiosk/event look. Keep in sync with the dropdown in
/// `HomePage` and `buildAppTheme`'s fallback.
const kAvailableFontFamilies = [
  'Poppins',
  'Inter',
  'Nunito',
  'Quicksand',
  'Montserrat',
  'Playfair Display',
];

/// Preset `logoStyle` values offered as quick "suggested logo" picks on
/// `HomePage`, for owners who don't want to upload a custom hero image.
const kSuggestedLogoStyles = ['spark', 'camera', 'star', 'gift', 'photo'];

/// Maps a `logoStyle` preset to the icon shown in the landing page's default
/// hero circle. Shared by `LandingPage` and `HomePage`'s suggested-logo
/// picker so the two stay in sync.
IconData logoStyleIcon(String style) => switch (style) {
      'camera' => Icons.camera_alt_rounded,
      'star' => Icons.star_rounded,
      'gift' => Icons.celebration_rounded,
      'photo' => Icons.photo_camera_rounded,
      _ => Icons.favorite_rounded,
    };

class BoothSettings {
  const BoothSettings({
    this.businessName = 'Snap & Smile',
    this.logoStyle = 'spark',
    this.fontFamily = 'Poppins',
    this.landingHeadline = '',
    this.landingSubtext = '',
    this.printHeaderText = '',
    this.adminPin = '1234',
    this.paperWidth = 80,
    this.printSpeed = 2,
    this.brightness = 0,
    this.contrast = 0,
    this.kioskMode = true,
    this.saveToGallery = true,
    this.showDate = true,
    this.showQrCode = true,
    this.showBorder = true,
    this.cameraEffectsEnabled = true,
    this.sessionTimeoutEnabled = true,
    this.sessionTimeoutSeconds = 60,
    this.printerConnectionType = 'bluetooth',
    this.printerAddress,
    this.printerName,
    this.printerUsbVendorId,
    this.printerUsbProductId,
    this.printerDotWidth,
    this.landingBackgroundPath,
    this.heroImagePath,
    this.printHeaderImagePath,
  });

  final String businessName;
  final String logoStyle;
  final String fontFamily;

  /// Custom landing-page headline/subtext, or empty to use the built-in
  /// defaults ("Strike a pose, create a memory!" / the description under
  /// it). Only shown when [heroImagePath] is null — a custom hero image
  /// replaces this text entirely.
  final String landingHeadline;
  final String landingSubtext;

  /// Fallback header text shown centered, auto-sized to fit, at the top of
  /// the "Default" print template when [printHeaderImagePath] is null.
  final String printHeaderText;

  final String adminPin;
  final int paperWidth;
  final int printSpeed;
  final int brightness;
  final int contrast;
  final bool kioskMode;
  final bool saveToGallery;
  final bool showDate;
  final bool showQrCode;
  final bool showBorder;
  final bool cameraEffectsEnabled;
  final bool sessionTimeoutEnabled;
  final int sessionTimeoutSeconds;

  /// Which transport the paired printer uses: 'bluetooth' or 'usb'. Set by
  /// `PrinterSetupPage`.
  final String printerConnectionType;

  /// The paired Bluetooth printer's MAC address, or null if none is paired
  /// yet (or the paired printer is USB — see [printerConnectionType]). Set
  /// by `PrinterSetupPage`.
  final String? printerAddress;
  final String? printerName;

  /// The paired USB printer's vendor/product IDs, or null if none is paired
  /// (or the paired printer is Bluetooth). Set by `PrinterSetupPage`.
  final String? printerUsbVendorId;
  final String? printerUsbProductId;

  /// The printer's *actual* dot width in pixels, if it doesn't match the
  /// standard 384 (58mm) / 576 (80mm) assumption — printing a raster image
  /// at the wrong declared width causes a diagonal shear (each row starts
  /// progressively more offset than the last) rather than a clean image.
  /// Null uses the standard width for `paperWidth`. Set by the alignment
  /// test pattern in `PrinterSetupPage`.
  final int? printerDotWidth;

  /// Persistent-storage path to a custom landing-page background image, or
  /// null to use the bundled `assets/images/landing_background.png`. Set by
  /// `HomePage`'s image picker.
  final String? landingBackgroundPath;

  /// Persistent-storage path to a custom hero image that replaces the
  /// landing page's entire icon/headline/subtext block, or null to use that
  /// default block. Set by `HomePage`'s image picker.
  final String? heroImagePath;

  /// Persistent-storage path to a custom header image shown at the top of
  /// the "Default" print template (the plain header/photos/footer/date/QR
  /// strip used for every layout — solo, trio, classic 4, and six strip —
  /// whenever no windowed template artwork matches the shot count), or null
  /// to show no header. Set by `HomePage`'s image picker.
  final String? printHeaderImagePath;

  BoothSettings copyWith({
    String? businessName,
    String? logoStyle,
    String? fontFamily,
    String? landingHeadline,
    String? landingSubtext,
    String? printHeaderText,
    String? adminPin,
    int? paperWidth,
    int? printSpeed,
    int? brightness,
    int? contrast,
    bool? kioskMode,
    bool? saveToGallery,
    bool? showDate,
    bool? showQrCode,
    bool? showBorder,
    bool? cameraEffectsEnabled,
    bool? sessionTimeoutEnabled,
    int? sessionTimeoutSeconds,
    String? printerConnectionType,
    String? printerAddress,
    String? printerName,
    String? printerUsbVendorId,
    String? printerUsbProductId,
    int? printerDotWidth,
    String? landingBackgroundPath,
    String? heroImagePath,
    String? printHeaderImagePath,

    /// Explicitly forgets the paired printer. Needed because `printerAddress`/
    /// `printerName` are themselves nullable, so passing `null` for those
    /// params already means "leave unchanged" — this is the only way to
    /// clear them.
    bool clearPrinter = false,

    /// Explicitly resets `printerDotWidth` back to the standard width for
    /// `paperWidth`, for the same reason as `clearPrinter` above.
    bool clearPrinterDotWidth = false,

    /// Explicitly resets the landing background to the bundled default, for
    /// the same reason as `clearPrinter` above.
    bool clearLandingBackground = false,

    /// Explicitly resets the hero block to the default icon/headline/subtext,
    /// for the same reason as `clearPrinter` above.
    bool clearHeroImage = false,

    /// Explicitly removes the print header image, for the same reason as
    /// `clearPrinter` above.
    bool clearPrintHeaderImage = false,
  }) =>
      BoothSettings(
        businessName: businessName ?? this.businessName,
        logoStyle: logoStyle ?? this.logoStyle,
        fontFamily: fontFamily ?? this.fontFamily,
        landingHeadline: landingHeadline ?? this.landingHeadline,
        landingSubtext: landingSubtext ?? this.landingSubtext,
        printHeaderText: printHeaderText ?? this.printHeaderText,
        adminPin: adminPin ?? this.adminPin,
        paperWidth: paperWidth ?? this.paperWidth,
        printSpeed: printSpeed ?? this.printSpeed,
        brightness: brightness ?? this.brightness,
        contrast: contrast ?? this.contrast,
        kioskMode: kioskMode ?? this.kioskMode,
        saveToGallery: saveToGallery ?? this.saveToGallery,
        showDate: showDate ?? this.showDate,
        showQrCode: showQrCode ?? this.showQrCode,
        showBorder: showBorder ?? this.showBorder,
        cameraEffectsEnabled: cameraEffectsEnabled ?? this.cameraEffectsEnabled,
        sessionTimeoutEnabled:
            sessionTimeoutEnabled ?? this.sessionTimeoutEnabled,
        sessionTimeoutSeconds:
            sessionTimeoutSeconds ?? this.sessionTimeoutSeconds,
        printerConnectionType: clearPrinter
            ? 'bluetooth'
            : (printerConnectionType ?? this.printerConnectionType),
        printerAddress:
            clearPrinter ? null : (printerAddress ?? this.printerAddress),
        printerName: clearPrinter ? null : (printerName ?? this.printerName),
        printerUsbVendorId: clearPrinter
            ? null
            : (printerUsbVendorId ?? this.printerUsbVendorId),
        printerUsbProductId: clearPrinter
            ? null
            : (printerUsbProductId ?? this.printerUsbProductId),
        printerDotWidth: clearPrinterDotWidth
            ? null
            : (printerDotWidth ?? this.printerDotWidth),
        landingBackgroundPath: clearLandingBackground
            ? null
            : (landingBackgroundPath ?? this.landingBackgroundPath),
        heroImagePath:
            clearHeroImage ? null : (heroImagePath ?? this.heroImagePath),
        printHeaderImagePath: clearPrintHeaderImage
            ? null
            : (printHeaderImagePath ?? this.printHeaderImagePath),
      );

  Map<String, Object> toJson() => {
        'businessName': businessName,
        'logoStyle': logoStyle,
        'fontFamily': fontFamily,
        'landingHeadline': landingHeadline,
        'landingSubtext': landingSubtext,
        'printHeaderText': printHeaderText,
        'adminPin': adminPin,
        'paperWidth': paperWidth,
        'printSpeed': printSpeed,
        'brightness': brightness,
        'contrast': contrast,
        'kioskMode': kioskMode,
        'saveToGallery': saveToGallery,
        'showDate': showDate,
        'showQrCode': showQrCode,
        'showBorder': showBorder,
        'cameraEffectsEnabled': cameraEffectsEnabled,
        'sessionTimeoutEnabled': sessionTimeoutEnabled,
        'sessionTimeoutSeconds': sessionTimeoutSeconds,
        'printerConnectionType': printerConnectionType,
        if (printerAddress != null) 'printerAddress': printerAddress!,
        if (printerName != null) 'printerName': printerName!,
        if (printerUsbVendorId != null)
          'printerUsbVendorId': printerUsbVendorId!,
        if (printerUsbProductId != null)
          'printerUsbProductId': printerUsbProductId!,
        if (printerDotWidth != null) 'printerDotWidth': printerDotWidth!,
        if (landingBackgroundPath != null)
          'landingBackgroundPath': landingBackgroundPath!,
        if (heroImagePath != null) 'heroImagePath': heroImagePath!,
        if (printHeaderImagePath != null)
          'printHeaderImagePath': printHeaderImagePath!,
      };

  factory BoothSettings.fromJson(Map<String, dynamic> json) => BoothSettings(
        businessName: json['businessName'] as String? ?? 'Snap & Smile',
        logoStyle: json['logoStyle'] as String? ?? 'spark',
        fontFamily: json['fontFamily'] as String? ?? 'Poppins',
        landingHeadline: json['landingHeadline'] as String? ?? '',
        landingSubtext: json['landingSubtext'] as String? ?? '',
        printHeaderText: json['printHeaderText'] as String? ?? '',
        adminPin: json['adminPin'] as String? ?? '1234',
        paperWidth: json['paperWidth'] as int? ?? 80,
        printSpeed: json['printSpeed'] as int? ?? 2,
        brightness: json['brightness'] as int? ?? 0,
        contrast: json['contrast'] as int? ?? 0,
        kioskMode: json['kioskMode'] as bool? ?? true,
        saveToGallery: json['saveToGallery'] as bool? ?? true,
        showDate: json['showDate'] as bool? ?? true,
        showQrCode: json['showQrCode'] as bool? ?? true,
        showBorder: json['showBorder'] as bool? ?? true,
        cameraEffectsEnabled: json['cameraEffectsEnabled'] as bool? ?? true,
        sessionTimeoutEnabled: json['sessionTimeoutEnabled'] as bool? ?? true,
        sessionTimeoutSeconds: json['sessionTimeoutSeconds'] as int? ?? 60,
        printerConnectionType:
            json['printerConnectionType'] as String? ?? 'bluetooth',
        printerAddress: json['printerAddress'] as String?,
        printerName: json['printerName'] as String?,
        printerUsbVendorId: json['printerUsbVendorId'] as String?,
        printerUsbProductId: json['printerUsbProductId'] as String?,
        printerDotWidth: json['printerDotWidth'] as int?,
        landingBackgroundPath: json['landingBackgroundPath'] as String?,
        heroImagePath: json['heroImagePath'] as String?,
        printHeaderImagePath: json['printHeaderImagePath'] as String?,
      );
}
