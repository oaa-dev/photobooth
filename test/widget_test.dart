import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:photobooth_app/app.dart';
import 'package:photobooth_app/settings/settings_controller.dart';

void main() {
  testWidgets('shows the branded landing screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final settings = await SettingsController.load(preferences);

    await tester.pumpWidget(PhotoboothApp(settings: settings));

    expect(find.text('Snap & Smile'), findsOneWidget);
    expect(find.text('START PHOTO SESSION'), findsOneWidget);
    expect(find.text('Photos are available by QR download for 24 hours.'),
        findsOneWidget);
  });
}
