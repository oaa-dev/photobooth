import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'printing/bluetooth_printer_controller.dart';
import 'settings/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final settings = await SettingsController.load(preferences);
  final printer = BluetoothPrinterController();

  runApp(PhotoboothApp(settings: settings, printer: printer));
}
