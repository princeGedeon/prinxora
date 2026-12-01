import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prinxora/core/database/local_database.dart';
import 'package:prinxora/features/workspace/models/workspace_item.dart';
import 'package:prinxora/services/backups/backup_service.dart';

void main() {
  test('restore saves previous contents and preserves Pomodoro settings without resuming', () async {
    final directory = Directory.systemTemp.createTempSync(
      'prinxora-backup-test-',
    );
    final path = '${directory.path}/workspace.sqlite';
    final db = LocalDatabase(path);
    try {
      final service = BackupService(db, path);
      final before = WorkspaceItem(kind: ItemKind.note, title: 'Avant');
      db.save(before);
      final imported = WorkspaceItem(kind: ItemKind.note, title: 'Après');
      final data = {
        ...db.snapshot(),
        'items': [imported.toJson()],
        'settings': {
          'focus': '{"deadline":"2099-01-01","work":40,"completed":3,"focusSeconds":7200}',
          'theme': 'dark',
        },
      };
      final preview = service.preview(jsonEncode(data));
      expect(preview.items.single.title, 'Après');
      expect(db.items.single.title, 'Avant');
      final safetyPath = await service.restore(preview);
      final safety = jsonDecode(
        await File(safetyPath).readAsString(),
      ) as Map<String, dynamic>;
      expect((safety['items'] as List).single['title'], 'Avant');
      expect(db.items.single.title, 'Après');
      expect((jsonDecode(db.setting('focus')!) as Map)['deadline'], isNull);
      expect((jsonDecode(db.setting('focus')!) as Map)['work'], 40);
      expect((jsonDecode(db.setting('focus')!) as Map)['completed'], 3);
      expect((jsonDecode(db.setting('focus')!) as Map)['focusSeconds'], 7200);
      expect(db.setting('theme'), 'dark');
    } finally {
      db.close();
      directory.deleteSync(recursive: true);
    }
  });
  test('invalid preview cannot replace any data', () {
    final db = LocalDatabase(':memory:');
    try {
      db.save(WorkspaceItem(kind: ItemKind.note, title: 'À conserver'));
      final service = BackupService(db, ':memory:');
      expect(
        () => service.preview('{"format":"other"}'),
        throwsFormatException,
      );
      expect(db.items.single.title, 'À conserver');
    } finally {
      db.close();
    }
  });
}
