import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../services/notifications/notification_driver.dart';
import '../../settings/controllers/language_controller.dart';
import '../../settings/models/sound_settings.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../models/notification_settings.dart';

final notificationDriverProvider = Provider<NotificationDriver>(
  (ref) => NativeNotificationDriver(),
);
final notificationSettingsProvider = Provider<AppNotificationSettings>(
  (ref) => AppNotificationSettings.fromPreferences(
    ref.watch(workspaceControllerProvider).preferences,
  ),
  dependencies: [workspaceControllerProvider],
);
final notificationControllerProvider = Provider<NotificationController>(
  NotificationController.new,
  dependencies: [
    notificationSettingsProvider,
    workspaceControllerProvider,
    workspaceRepositoryProvider,
    profileIdentityProvider,
    languageProvider,
  ],
);

final reminderMonitorProvider = Provider<void>(
  (ref) {
    final settings = ref.watch(notificationSettingsProvider);
    if (!settings.enabled || !settings.deadlines) {
      return;
    }
    final controller = ref.watch(notificationControllerProvider);
    void scan() {
      if (ref.mounted) {
        unawaited(controller.checkDeadlines().catchError((Object _) {}));
      }
    }

    final timer = Timer.periodic(const Duration(seconds: 30), (_) => scan());
    ref.onDispose(timer.cancel);
    Future<void>.microtask(scan);
  },
  dependencies: [notificationSettingsProvider, notificationControllerProvider],
);

int stableNotificationId(String value) {
  var hash = 2166136261;
  for (final unit in value.codeUnits) {
    hash = ((hash ^ unit) * 16777619) & 0x7fffffff;
  }
  return hash;
}

class NotificationController {
  NotificationController(this.ref);
  final Ref ref;
  bool _checking = false;
  String _text(String key) =>
      AppStrings(Locale(ref.read(languageProvider))).text(key);
  String get _profile => ref.read(profileIdentityProvider)?.id ?? 'local';
  String get _title =>
      'Prinxora · ${ref.read(profileIdentityProvider)?.name ?? ref.read(workspaceControllerProvider.notifier).name}';
  Future<void> setEnabled(bool value) async {
    if (value) {
      final granted = await ref
          .read(notificationDriverProvider)
          .requestPermission();
      if (!ref.mounted) {
        return;
      }
      if (!granted) {
        throw StateError(
          'Autorisation refusée. Vérifiez les paramètres de notifications du système.',
        );
      }
    }
    if (ref.mounted) {
      ref
          .read(workspaceControllerProvider.notifier)
          .preference('notifications.enabled', '$value');
    }
  }

  void setCategory(String key, bool value) {
    if (!['pomodoro', 'deadlines', 'showTitles'].contains(key)) {
      throw ArgumentError('Unknown notification category');
    }
    ref
        .read(workspaceControllerProvider.notifier)
        .preference('notifications.$key', '$value');
  }

  Future<void> test() async {
    final settings = ref.read(notificationSettingsProvider);
    if (!settings.enabled) {
      throw StateError('Activez d’abord les notifications.');
    }
    await ref
        .read(notificationDriverProvider)
        .show(
          stableNotificationId('$_profile/test'),
          _title,
          _text('Notification de test Prinxora.'),
        );
  }

  Future<void> phaseFinished(FocusCue phase, String occurrence) async {
    final settings = ref.read(notificationSettingsProvider);
    if (!settings.enabled || !settings.pomodoro) {
      return;
    }
    final label = switch (phase) {
      FocusCue.work => 'Session de concentration terminée.',
      FocusCue.short => 'Pause courte terminée.',
      FocusCue.long => 'Pause longue terminée.',
    };
    await _once('phase/$occurrence/${phase.name}', _text(label));
  }

  Map<String, int> _ledger() {
    try {
      return Map<String, int>.from(
        jsonDecode(
          ref
                  .read(workspaceRepositoryProvider)
                  .preference('notifications.sent') ??
              '{}',
        ) as Map,
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> _once(String token, String body) async {
    if (!ref.mounted || !ref.read(notificationSettingsProvider).enabled) {
      return;
    }
    final repository = ref.read(workspaceRepositoryProvider);
    final ledger = _ledger();
    if (ledger.containsKey(token)) {
      return;
    }
    ledger[token] = DateTime.now().millisecondsSinceEpoch;
    final entries = ledger.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    repository.setPreferences({
      'notifications.sent': jsonEncode(
        Map.fromEntries(
          entries.where(
            (e) =>
                e.value >=
                DateTime.now()
                    .subtract(const Duration(days: 1))
                    .millisecondsSinceEpoch,
          ),
        ),
      ),
    });
    try {
      if (!ref.mounted) {
        return;
      }
      await ref
          .read(notificationDriverProvider)
          .show(stableNotificationId('$_profile/$token'), _title, body);
    } catch (_) {
      if (ref.mounted) {
        final current = _ledger()..remove(token);
        repository.setPreferences({'notifications.sent': jsonEncode(current)});
      }
      rethrow;
    }
  }

  Future<void> checkDeadlines({DateTime? now}) async {
    if (_checking || !ref.mounted) {
      return;
    }
    final settings = ref.read(notificationSettingsProvider);
    if (!settings.enabled || !settings.deadlines) {
      return;
    }
    _checking = true;
    try {
      final clock = now ?? DateTime.now();
      final tasks = ref
          .read(workspaceControllerProvider.notifier)
          .of(ItemKind.task)
          .where((i) => !i.done && i.due != null)
          .toList();
      for (final task in tasks) {
        if (!ref.mounted) {
          return;
        }
        if (!ref.read(notificationSettingsProvider).deadlines) {
          return;
        }
        final difference = task.due!.difference(clock);
        if (difference < const Duration(minutes: -1) ||
            difference > const Duration(minutes: 5)) {
          continue;
        }
        await _once(
          'task/${task.id}/${task.due!.toUtc().toIso8601String()}',
          settings.showTitles
              ? task.title
              : _text('Une tâche arrive à échéance.'),
        );
      }
    } finally {
      _checking = false;
    }
  }
}
