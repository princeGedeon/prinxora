import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prinxora/core/database/local_database.dart';
import 'package:prinxora/features/workspace/models/workspace_item.dart';

void main() {
  late LocalDatabase db;
  setUp(() => db = LocalDatabase(':memory:'));
  tearDown(() => db.close());

  test('SQLite creates schema and saves all item fields', () {
    final project = WorkspaceItem(kind: ItemKind.project, title: 'Recherche');
    final item = WorkspaceItem(
      kind: ItemKind.task,
      title: 'Lire l’article',
      body: 'Éléments 日本語 🧪',
      projectId: project.id,
      start: DateTime(2026, 12, 3, 10),
      due: DateTime(2026, 12, 3, 12),
    );
    db.save(project);
    db.save(item);
    final restored = db.items.firstWhere((i) => i.id == item.id);
    expect(restored.toJson(), item.toJson());
    db.save(item.withStatus('done'));
    expect(db.items.firstWhere((i) => i.id == item.id).done, isTrue);
  });
  test('data persists after close and reopening a file database', () {
    final directory = Directory.systemTemp.createTempSync('prinxora-test-');
    final path = '${directory.path}/test.sqlite';
    final first = LocalDatabase(path);
    first.save(WorkspaceItem(kind: ItemKind.note, title: 'Persistante'));
    first.close();
    final second = LocalDatabase(path);
    expect(second.items.single.title, 'Persistante');
    second.close();
    directory.deleteSync(recursive: true);
  });
  test('foreign keys reject dangling relations', () {
    expect(
      () => db.save(
        WorkspaceItem(
          kind: ItemKind.task,
          title: 'Invalide',
          projectId: 'missing',
        ),
      ),
      throwsA(anything),
    );
    expect(db.items, isEmpty);
  });
  test('backup restores items, preferences and routine history atomically', () {
    final goal = WorkspaceItem(kind: ItemKind.goal, title: 'Objectif');
    final project = WorkspaceItem(
      kind: ItemKind.project,
      title: 'Projet',
      goalId: goal.id,
    );
    final routine = WorkspaceItem(kind: ItemKind.routine, title: 'Lire');
    db.save(goal);
    db.save(project);
    db.save(routine);
    db.setSetting('theme', 'dark');
    db.toggleCheck(routine.id, '2026-12-01');
    final backup = jsonDecode(db.encodeSnapshot()) as Map<String, dynamic>;
    db.save(WorkspaceItem(kind: ItemKind.note, title: 'À remplacer'));
    db.restore(backup);
    expect(db.items.length, 3);
    expect(db.setting('theme'), 'dark');
    expect(db.checked(routine.id, '2026-12-01'), isTrue);
    expect(db.items.firstWhere((i) => i.id == project.id).goalId, goal.id);
  });
  test('invalid backup cannot destroy current data', () {
    final item = WorkspaceItem(kind: ItemKind.task, title: 'À conserver');
    db.save(item);
    final backup = db.snapshot();
    (backup['items'] as List).add({
      ...item.toJson(),
      'id': 'new',
      'projectId': 'missing',
    });
    expect(() => db.restore(backup), throwsFormatException);
    expect(db.items.single.id, item.id);
  });
  test(
    'SQL transaction rolls back replacement when routine checks duplicate',
    () {
      final routine = WorkspaceItem(kind: ItemKind.routine, title: 'Lecture');
      db.save(routine);
      db.toggleCheck(routine.id, '2026-12-01');
      final backup = db.snapshot();
      (backup['checks'] as List).add({
        'item_id': routine.id,
        'day': '2026-12-01',
      });
      expect(() => db.restore(backup), throwsA(anything));
      expect(db.items.single.id, routine.id);
      expect(db.checks.length, 1);
    },
  );
  test('duplicate item ids and future backup versions are rejected', () {
    final item = WorkspaceItem(kind: ItemKind.note, title: 'Note');
    db.save(item);
    final backup = db.snapshot();
    (backup['items'] as List).add(item.toJson());
    expect(() => db.restore(backup), throwsFormatException);
    expect(
      () => db.restore({...db.snapshot(), 'version': 999}),
      throwsFormatException,
    );
  });
  test('archiving preserves data and links', () {
    final project = WorkspaceItem(kind: ItemKind.project, title: 'Projet');
    db.save(project);
    final task = WorkspaceItem(
      kind: ItemKind.task,
      title: 'Action',
      projectId: project.id,
    );
    db.save(task);
    db.save(project.withStatus('archived'));
    expect(db.items.length, 2);
    expect(db.items.firstWhere((i) => i.id == task.id).projectId, project.id);
  });
}
