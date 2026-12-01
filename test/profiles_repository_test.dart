import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:prinxora/core/database/local_database.dart';
import 'package:prinxora/features/profiles/models/local_profile.dart';
import 'package:prinxora/features/profiles/repositories/profiles_repository.dart';
import 'package:prinxora/features/workspace/models/workspace_item.dart';

void main() {
  late Directory directory;
  late ProfilesRepository repository;
  setUp(() {
    directory = Directory.systemTemp.createTempSync('prinxora-profiles-');
    repository = ProfilesRepository(directory.path);
  });
  tearDown(() {
    repository.close();
    directory.deleteSync(recursive: true);
  });

  test('new installation has one default profile and an existing database', () {
    expect(repository.load().available.length, 1);
    expect(repository.load().active.id, 'default');
    expect(
      File(repository.databasePath(repository.load().active)).existsSync(),
      isTrue,
    );
  });
  test('legacy SQLite database is adopted without copying or losing data', () {
    repository.close();
    final legacy = LocalDatabase(p.join(directory.path, 'prinxora.sqlite'));
    legacy.save(WorkspaceItem(kind: ItemKind.note, title: 'Avant les profils'));
    legacy.close();
    File(p.join(directory.path, 'profiles.sqlite')).deleteSync();
    repository = ProfilesRepository(directory.path);
    final session = repository.openSession('default');
    expect(session.database.items.single.title, 'Avant les profils');
    expect(session.path, p.join(directory.path, 'prinxora.sqlite'));
    session.close();
  });
  test(
    'each profile has independent items preferences and routine history',
    () {
      final a = repository.openSession('default');
      final routine = WorkspaceItem(kind: ItemKind.routine, title: 'Lecture');
      a.database.save(routine);
      a.database.toggleCheck(routine.id, '2026-12-01');
      a.database.setSetting('theme', 'dark');
      a.close();
      final profile = repository.create(
        'Recherche',
        color: profileColors[1],
        avatar: 'science',
      );
      final b = repository.openSession(profile.id);
      expect(b.database.items, isEmpty);
      expect(b.database.checks, isEmpty);
      expect(b.database.setting('theme'), isNull);
      expect(b.database.setting('onboarded'), isNull);
      b.database.save(WorkspaceItem(kind: ItemKind.task, title: 'Article'));
      b.close();
      final again = repository.openSession('default');
      expect(again.database.items.single.id, routine.id);
      expect(again.database.setting('theme'), 'dark');
      expect(again.database.checked(routine.id, '2026-12-01'), isTrue);
      again.close();
    },
  );
  test('active profile and its metadata survive repository recreation', () {
    final profile = repository.create('Recherche');
    repository.activate(profile.id);
    repository.edit(profile.id, 'Doctorat', profileColors[2], 'school');
    repository.close();
    repository = ProfilesRepository(directory.path);
    expect(repository.load().active.name, 'Doctorat');
    expect(repository.load().active.id, profile.id);
    expect(repository.load().active.avatar, 'school');
  });
  test('archiving is reversible and never removes profile files', () {
    final profile = repository.create('Travail');
    repository.archive(profile.id);
    expect(repository.load().available.length, 1);
    expect(File(repository.databasePath(profile)).existsSync(), isTrue);
    expect(() => repository.activate(profile.id), throwsStateError);
    repository.unarchive(profile.id);
    repository.activate(profile.id);
    expect(repository.load().active.id, profile.id);
  });
  test('active or last profile cannot be archived', () {
    expect(() => repository.archive('default'), throwsStateError);
    expect(repository.load().available.length, 1);
  });
  test('invalid metadata and traversal paths are rejected', () {
    expect(() => repository.create(' '), throwsFormatException);
    expect(
      () => repository.create('A', avatar: 'invalid'),
      throwsFormatException,
    );
    expect(() => repository.create('A', color: 0), throwsFormatException);
    expect(
      () => repository.databasePath(
        const LocalProfile(
          id: 'bad',
          name: 'Bad',
          color: 0,
          avatar: 'person',
          databaseKey: '../escape.sqlite',
        ),
      ),
      throwsFormatException,
    );
  });
  test('missing profile file cannot silently become an empty workspace', () {
    final profile = repository.create('Recherche');
    File(repository.databasePath(profile)).deleteSync();
    expect(
      () => repository.activate(profile.id),
      throwsA(isA<FileSystemException>()),
    );
    expect(repository.load().active.id, 'default');
    expect(File(repository.databasePath(profile)).existsSync(), isFalse);
  });
  test('missing default file is not recreated after initialization', () {
    final path = repository.databasePath(repository.load().active);
    File(path).deleteSync();
    expect(
      () => repository.openSession('default'),
      throwsA(isA<FileSystemException>()),
    );
    expect(File(path).existsSync(), isFalse);
  });
}
