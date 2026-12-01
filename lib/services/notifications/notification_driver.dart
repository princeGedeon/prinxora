import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path/path.dart' as p;

abstract interface class NotificationDriver {
  Future<bool> requestPermission();
  Future<void> show(int id, String title, String body);
}

/// Process-wide, content-free adapter. Profile ownership lives in the controller.
class NativeNotificationDriver implements NotificationDriver {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _initializing;
  Future<void> _ensureInitialized() =>
      _initializing ??= _initialize().catchError((Object error) {
        _initializing = null;
        throw error;
      });
  Future<void> _initialize() async {
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    final success = await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('prinxora_notification'),
        iOS: darwin,
        macOS: darwin,
        linux: const LinuxInitializationSettings(
          defaultActionName: 'Open Prinxora',
        ),
        windows: WindowsInitializationSettings(
          appName: 'Prinxora',
          appUserModelId: 'io.github.princegedeon.prinxora',
          guid: '5dfadfcb-4d60-4998-98cd-10a70310d149',
          iconPath: p.join(
            p.dirname(Platform.resolvedExecutable),
            'data',
            'flutter_assets',
            'assets',
            'brand',
            'prinxora.png',
          ),
        ),
      ),
    );
    if (success == false) {
      throw StateError('Le système de notifications est indisponible.');
    }
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    if (Platform.isAndroid) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    if (Platform.isIOS) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: false, sound: false) ??
          false;
    }
    if (Platform.isMacOS) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                MacOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: false, sound: false) ??
          false;
    }
    return true;
  }

  @override
  Future<void> show(int id, String title, String body) async {
    await _ensureInitialized();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: const AndroidNotificationDetails(
          'prinxora_reminders_v1',
          'Prinxora reminders',
          channelDescription: 'Pomodoro and task deadlines',
          playSound: false,
          enableVibration: false,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: false,
          presentBadge: false,
        ),
        macOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: false,
          presentBadge: false,
        ),
        linux: const LinuxNotificationDetails(),
        windows: WindowsNotificationDetails(
          audio: WindowsNotificationAudio.silent(),
        ),
      ),
    );
  }
}
