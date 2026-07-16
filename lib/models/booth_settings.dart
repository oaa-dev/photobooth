class BoothSettings {
  const BoothSettings({
    this.businessName = 'Snap & Smile',
    this.headerText = 'MAKE A MEMORY',
    this.footerText = 'Thank you for posing!',
    this.logoStyle = 'spark',
    this.adminPin = '1234',
    this.captureCount = 10,
    this.paperWidth = 80,
    this.printSpeed = 2,
    this.brightness = 0,
    this.contrast = 0,
    this.kioskMode = true,
    this.saveToGallery = true,
    this.showDate = true,
    this.showQrCode = true,
    this.showBorder = true,
  });

  final String businessName;
  final String headerText;
  final String footerText;
  final String logoStyle;
  final String adminPin;
  final int captureCount;
  final int paperWidth;
  final int printSpeed;
  final int brightness;
  final int contrast;
  final bool kioskMode;
  final bool saveToGallery;
  final bool showDate;
  final bool showQrCode;
  final bool showBorder;

  BoothSettings copyWith({
    String? businessName,
    String? headerText,
    String? footerText,
    String? logoStyle,
    String? adminPin,
    int? captureCount,
    int? paperWidth,
    int? printSpeed,
    int? brightness,
    int? contrast,
    bool? kioskMode,
    bool? saveToGallery,
    bool? showDate,
    bool? showQrCode,
    bool? showBorder,
  }) =>
      BoothSettings(
        businessName: businessName ?? this.businessName,
        headerText: headerText ?? this.headerText,
        footerText: footerText ?? this.footerText,
        logoStyle: logoStyle ?? this.logoStyle,
        adminPin: adminPin ?? this.adminPin,
        captureCount: captureCount ?? this.captureCount,
        paperWidth: paperWidth ?? this.paperWidth,
        printSpeed: printSpeed ?? this.printSpeed,
        brightness: brightness ?? this.brightness,
        contrast: contrast ?? this.contrast,
        kioskMode: kioskMode ?? this.kioskMode,
        saveToGallery: saveToGallery ?? this.saveToGallery,
        showDate: showDate ?? this.showDate,
        showQrCode: showQrCode ?? this.showQrCode,
        showBorder: showBorder ?? this.showBorder,
      );

  Map<String, Object> toJson() => {
        'businessName': businessName,
        'headerText': headerText,
        'footerText': footerText,
        'logoStyle': logoStyle,
        'adminPin': adminPin,
        'captureCount': captureCount,
        'paperWidth': paperWidth,
        'printSpeed': printSpeed,
        'brightness': brightness,
        'contrast': contrast,
        'kioskMode': kioskMode,
        'saveToGallery': saveToGallery,
        'showDate': showDate,
        'showQrCode': showQrCode,
        'showBorder': showBorder,
      };

  factory BoothSettings.fromJson(Map<String, dynamic> json) => BoothSettings(
        businessName: json['businessName'] as String? ?? 'Snap & Smile',
        headerText: json['headerText'] as String? ?? 'MAKE A MEMORY',
        footerText: json['footerText'] as String? ?? 'Thank you for posing!',
        logoStyle: json['logoStyle'] as String? ?? 'spark',
        adminPin: json['adminPin'] as String? ?? '1234',
        captureCount: json['captureCount'] as int? ?? 10,
        paperWidth: json['paperWidth'] as int? ?? 80,
        printSpeed: json['printSpeed'] as int? ?? 2,
        brightness: json['brightness'] as int? ?? 0,
        contrast: json['contrast'] as int? ?? 0,
        kioskMode: json['kioskMode'] as bool? ?? true,
        saveToGallery: json['saveToGallery'] as bool? ?? true,
        showDate: json['showDate'] as bool? ?? true,
        showQrCode: json['showQrCode'] as bool? ?? true,
        showBorder: json['showBorder'] as bool? ?? true,
      );
}
