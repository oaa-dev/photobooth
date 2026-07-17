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
        sessionTimeoutEnabled: sessionTimeoutEnabled ?? this.sessionTimeoutEnabled,
        sessionTimeoutSeconds: sessionTimeoutSeconds ?? this.sessionTimeoutSeconds,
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
      );
}
