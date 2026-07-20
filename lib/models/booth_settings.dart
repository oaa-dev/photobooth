class BoothSettings {
  const BoothSettings({
    this.businessName = 'Snap & Smile',
    this.headerText = 'MAKE A MEMORY',
    this.footerText = 'Thank you for posing!',
    this.logoStyle = 'spark',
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
    this.printerAddress,
    this.printerName,
    this.printerDotWidth,
  });

  final String businessName;
  final String headerText;
  final String footerText;
  final String logoStyle;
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

  /// The paired thermal printer's MAC address, or null if none is paired
  /// yet. Set by `PrinterSetupPage`.
  final String? printerAddress;
  final String? printerName;

  /// The printer's *actual* dot width in pixels, if it doesn't match the
  /// standard 384 (58mm) / 576 (80mm) assumption — printing a raster image
  /// at the wrong declared width causes a diagonal shear (each row starts
  /// progressively more offset than the last) rather than a clean image.
  /// Null uses the standard width for `paperWidth`. Set by the alignment
  /// test pattern in `PrinterSetupPage`.
  final int? printerDotWidth;

  BoothSettings copyWith({
    String? businessName,
    String? headerText,
    String? footerText,
    String? logoStyle,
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
    String? printerAddress,
    String? printerName,
    int? printerDotWidth,

    /// Explicitly forgets the paired printer. Needed because `printerAddress`/
    /// `printerName` are themselves nullable, so passing `null` for those
    /// params already means "leave unchanged" — this is the only way to
    /// clear them.
    bool clearPrinter = false,

    /// Explicitly resets `printerDotWidth` back to the standard width for
    /// `paperWidth`, for the same reason as `clearPrinter` above.
    bool clearPrinterDotWidth = false,
  }) =>
      BoothSettings(
        businessName: businessName ?? this.businessName,
        headerText: headerText ?? this.headerText,
        footerText: footerText ?? this.footerText,
        logoStyle: logoStyle ?? this.logoStyle,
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
        printerAddress:
            clearPrinter ? null : (printerAddress ?? this.printerAddress),
        printerName: clearPrinter ? null : (printerName ?? this.printerName),
        printerDotWidth: clearPrinterDotWidth
            ? null
            : (printerDotWidth ?? this.printerDotWidth),
      );

  Map<String, Object> toJson() => {
        'businessName': businessName,
        'headerText': headerText,
        'footerText': footerText,
        'logoStyle': logoStyle,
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
        if (printerAddress != null) 'printerAddress': printerAddress!,
        if (printerName != null) 'printerName': printerName!,
        if (printerDotWidth != null) 'printerDotWidth': printerDotWidth!,
      };

  factory BoothSettings.fromJson(Map<String, dynamic> json) => BoothSettings(
        businessName: json['businessName'] as String? ?? 'Snap & Smile',
        headerText: json['headerText'] as String? ?? 'MAKE A MEMORY',
        footerText: json['footerText'] as String? ?? 'Thank you for posing!',
        logoStyle: json['logoStyle'] as String? ?? 'spark',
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
        printerAddress: json['printerAddress'] as String?,
        printerName: json['printerName'] as String?,
        printerDotWidth: json['printerDotWidth'] as int?,
      );
}
