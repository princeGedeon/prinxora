import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../core/database/local_database.dart';
import '../../features/workspace/models/workspace_item.dart';
import '../../features/profiles/models/local_profile.dart';
import '../../features/pomodoro/models/focus_state.dart';

class BackupPreview {
  BackupPreview(this.data, this.items);
  final Map<String, dynamic> data;
  final List<WorkspaceItem> items;
  String? get sourceProfileName {
    final value = data['profile'];
    return value is Map && value['name'] is String
        ? value['name'] as String
        : null;
  }
}

class BackupService {
  BackupService(this._database, this.databasePath, {this.profile});
  final LocalDatabase _database;
  final String databasePath;
  final LocalProfile? profile;
  String encode() => const JsonEncoder.withIndent('  ').convert({
    ..._database.snapshot(),
    if (profile != null) 'profile': {'id': profile!.id, 'name': profile!.name},
  });
  BackupPreview preview(String content) {
    final data = jsonDecode(content) as Map<String, dynamic>;
    return BackupPreview(data, LocalDatabase.validateSnapshot(data));
  }

  Future<String> restore(BackupPreview preview) async {
    // Validate again because caller-owned preview data may have changed.
    LocalDatabase.validateSnapshot(preview.data);
    final restored = Map<String, dynamic>.from(preview.data);
    final preferences = Map<String, dynamic>.from(
      preview.data['settings'] as Map,
    );
    if (preferences['focus'] case final String raw) {
      try {
        final focus = FocusState.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        final remaining = focus.deadline == null
            ? focus.remaining
            : (focus.deadline!.difference(DateTime.now()).inMilliseconds / 1000)
                  .ceil()
                  .clamp(0, focus.duration);
        preferences['focus'] = jsonEncode(
          focus.change({'deadline': null, 'remaining': remaining}).toJson(),
        );
      } catch (_) {
        throw const FormatException('État Pomodoro de la sauvegarde invalide.');
      }
    }
    // Permission belongs to this device/session, not to an imported backup.
    preferences['notifications.enabled'] = 'false';
    restored['settings'] = preferences;
    final safetyPath = p.join(
      p.dirname(databasePath),
      'avant-restauration-${DateTime.now().microsecondsSinceEpoch}.json',
    );
    await File(safetyPath).writeAsString(encode(), flush: true);
    _database.restore(restored);
    return safetyPath;
  }
}
