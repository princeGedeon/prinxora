import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:prinxora/services/notifications/notification_driver.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('native Windows notification API accepts a silent test banner', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox.shrink());
    final driver = NativeNotificationDriver();
    await tester.runAsync(() async {
      expect(await driver.requestPermission(), isTrue);
      await driver.show(
        1939389,
        'Prinxora',
        'Notification de test technique, sans données personnelles.',
      );
    });
  });
}
