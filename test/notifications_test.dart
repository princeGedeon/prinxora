import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prinxora/core/database/local_database.dart';
import 'package:prinxora/core/providers.dart';
import 'package:prinxora/features/notifications/controllers/notification_controller.dart';
import 'package:prinxora/features/settings/models/sound_settings.dart';
import 'package:prinxora/features/workspace/controllers/workspace_controller.dart';
import 'package:prinxora/features/workspace/models/workspace_item.dart';
import 'package:prinxora/services/notifications/notification_driver.dart';

class TestNotificationDriver implements NotificationDriver {
  bool granted = true, fail = false;
  final List<(int, String, String)> shown = [];
  @override
  Future<bool> requestPermission() async => granted;
  @override
  Future<void> show(int id, String title, String body) async {
    if (fail) {
      throw StateError('Notification service unavailable');
    }
    shown.add((id, title, body));
  }
}

void main() {
  late LocalDatabase db;
  late ProviderContainer container;
  late TestNotificationDriver driver;
  late NotificationController controller;
  setUp(() {
    db = LocalDatabase(':memory:');
    driver = TestNotificationDriver();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        notificationDriverProvider.overrideWithValue(driver),
      ],
    );
    controller = container.read(notificationControllerProvider);
  });
  tearDown(() {
    container.dispose();
    db.close();
  });
  test(
    'notifications are off by default and do not call the native plugin',
    () async {
      await controller.phaseFinished(FocusCue.work, 'one');
      await controller.checkDeadlines();
      expect(driver.shown, isEmpty);
    },
  );
  test('permission denial does not enable notifications', () async {
    driver.granted = false;
    await expectLater(controller.setEnabled(true), throwsStateError);
    expect(container.read(notificationSettingsProvider).enabled, isFalse);
  });
  test(
    'phase occurrence is notified once even after controller recreation',
    () async {
      await controller.setEnabled(true);
      await controller.phaseFinished(FocusCue.work, 'one');
      await controller.phaseFinished(FocusCue.work, 'one');
      container.invalidate(notificationControllerProvider);
      controller = container.read(notificationControllerProvider);
      await controller.phaseFinished(FocusCue.work, 'one');
      expect(driver.shown.length, 1);
      controller.setCategory('pomodoro', false);
      await controller.phaseFinished(FocusCue.short, 'two');
      expect(driver.shown.length, 1);
    },
  );
  test('deadlines are filtered deduplicated and task titles stay private by default', () async {
    final now = DateTime(2026, 12, 1, 10);
    final workspace = container.read(workspaceControllerProvider.notifier);
    workspace.batch([
      WorkspaceItem(
        kind: ItemKind.task,
        title: 'Private task name',
        due: now.add(const Duration(minutes: 3)),
      ),
      WorkspaceItem(
        kind: ItemKind.task,
        title: 'Old',
        due: now.subtract(const Duration(hours: 2)),
      ),
      WorkspaceItem(
        kind: ItemKind.task,
        title: 'Done',
        status: 'done',
        due: now,
      ),
      WorkspaceItem(
        kind: ItemKind.task,
        title: 'Later',
        due: now.add(const Duration(hours: 1)),
      ),
    ]);
    await controller.setEnabled(true);
    await controller.checkDeadlines(now: now);
    await controller.checkDeadlines(now: now);
    expect(driver.shown.length, 1);
    expect(driver.shown.single.$3, isNot(contains('Private task name')));
  });
  test(
    'a failed native call can be retried without losing the reminder',
    () async {
      await controller.setEnabled(true);
      driver.fail = true;
      await expectLater(
        controller.phaseFinished(FocusCue.work, 'one'),
        throwsStateError,
      );
      driver.fail = false;
      await controller.phaseFinished(FocusCue.work, 'one');
      expect(driver.shown.length, 1);
    },
  );
  test('notification identifiers are stable and distinguish profiles', () {
    expect(stableNotificationId('a/task'), stableNotificationId('a/task'));
    expect(
      stableNotificationId('a/task'),
      isNot(stableNotificationId('b/task')),
    );
  });
}
