import 'package:sqlite3/sqlite3.dart';

import '../../features/profiles/models/local_profile.dart';

/// Separate catalog: never contains workspace items or user secrets.
class ProfileRegistry {
  ProfileRegistry(String path) : _db = sqlite3.open(path) {
    _db.execute('PRAGMA foreign_keys=ON');
    _db.execute('PRAGMA busy_timeout=5000');
    final version = _db.select('PRAGMA user_version').first.values.first as int;
    if (version > 1) {
      _db.close();
      throw StateError(
        'Registre de profils plus récent que cette application.',
      );
    }
    if (version == 0) {
      transaction(() {
        _db.execute('''CREATE TABLE profiles (
          id TEXT PRIMARY KEY, name TEXT NOT NULL, color INTEGER NOT NULL,
          avatar TEXT NOT NULL, database_key TEXT UNIQUE NOT NULL,
          archived INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL)''');
        _db.execute(
          'CREATE TABLE preferences (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
        _db.execute('PRAGMA user_version=1');
      });
    }
  }
  final Database _db;
  void transaction(void Function() operation) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      operation();
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  List<LocalProfile> get profiles => _db
      .select('SELECT * FROM profiles ORDER BY created_at, id')
      .map(
        (r) => LocalProfile(
          id: r['id'] as String,
          name: r['name'] as String,
          color: r['color'] as int,
          avatar: r['avatar'] as String,
          databaseKey: r['database_key'] as String,
          archived: r['archived'] == 1,
        ),
      )
      .toList();
  String? get activeId {
    final rows = _db.select(
      "SELECT value FROM preferences WHERE key='activeProfile'",
    );
    return rows.isEmpty ? null : rows.single['value'] as String;
  }

  void setActive(String id) => _db.execute(
    "INSERT INTO preferences VALUES ('activeProfile', ?) ON CONFLICT(key) DO UPDATE SET value=excluded.value",
    [id],
  );
  void insert(LocalProfile profile) =>
      _db.execute('INSERT INTO profiles VALUES (?, ?, ?, ?, ?, ?, ?)', [
        profile.id,
        profile.name,
        profile.color,
        profile.avatar,
        profile.databaseKey,
        profile.archived ? 1 : 0,
        DateTime.now().toUtc().toIso8601String(),
      ]);
  void update(LocalProfile profile) => _db.execute(
    'UPDATE profiles SET name=?, color=?, avatar=?, archived=? WHERE id=?',
    [
      profile.name,
      profile.color,
      profile.avatar,
      profile.archived ? 1 : 0,
      profile.id,
    ],
  );
  void close() => _db.close();
}
