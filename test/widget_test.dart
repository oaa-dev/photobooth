import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:photobooth_app/app.dart';
import 'package:photobooth_app/printing/bluetooth_printer_controller.dart';
import 'package:photobooth_app/settings/settings_controller.dart';

void main() {
  testWidgets('shows the branded landing screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final settings = await SettingsController.load(preferences);
    final printer = BluetoothPrinterController();

    await tester
        .pumpWidget(PhotoboothApp(settings: settings, printer: printer));

    expect(find.text('Snap & Smile'), findsOneWidget);
    expect(find.text('Tap to Start'), findsOneWidget);
    expect(find.text('Strike a pose,\ncreate a memory!'), findsOneWidget);
  });
}
