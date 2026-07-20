import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'guest/landing_page.dart';
import 'printing/bluetooth_printer_controller.dart';
import 'settings/settings_controller.dart';
import 'shared/app_theme.dart';
import 'shared/inactivity_watcher.dart';

class PhotoboothApp extends StatefulWidget {
  const PhotoboothApp(
      {required this.settings, required this.printer, super.key});

  final SettingsController settings;
  final BluetoothPrinterController printer;

  @override
  State<PhotoboothApp> createState() => _PhotoboothAppState();
}

class _PhotoboothAppState extends State<PhotoboothApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _routeObserver = InactivityRouteObserver();
  bool? _immersive;

  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_syncKioskMode);
    _syncKioskMode();
  }

  @override
  void dispose() {
    widget.settings.removeListener(_syncKioskMode);
    super.dispose();
  }

  void _syncKioskMode() {
    final kiosk = widget.settings.value.kioskMode;
    if (_immersive == kiosk) {
      return;
    }
    _immersive = kiosk;
    SystemChrome.setEnabledSystemUIMode(
      kiosk ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: widget.settings,
        builder: (context, _) => MaterialApp(
          navigatorKey: _navigatorKey,
          navigatorObservers: [_routeObserver],
          title: widget.settings.value.businessName,
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(fontFamily: widget.settings.value.fontFamily),
          builder: (context, child) => InactivityWatcher(
            settings: widget.settings,
            navigatorKey: _navigatorKey,
            routeObserver: _routeObserver,
            child: child!,
          ),
          home: LandingPage(settings: widget.settings, printer: widget.printer),
        ),
      );
}
