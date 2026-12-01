import 'dart:convert';

import 'package:sqlite3/sqlite3.dart';

import '../../features/workspace/models/workspace_item.dart';

/// Repository boundary: the UI never accesses SQL. Versioned native SQLite.
class LocalDatabase {
  LocalDatabase(String path) : _db = sqlite3.open(path) {
    _db.execute('PRAGMA foreign_keys = ON');
    _db.execute('PRAGMA busy_timeout = 5000');
    final version = _db.select('PRAGMA user_version').first.values.first as int;
    if (version > 1) {
      _db.close();
      throw StateError('Base créée par une version plus récente de Prinxora.');
    }
    if (version == 0) {
      transaction(() {
        _db.execute(
          '''CREATE TABLE items (
          id TEXT PRIMARY KEY, kind TEXT NOT NULL, title TEXT NOT NULL,
          body TEXT NOT NULL, status TEXT NOT NULL, priority INTEGER NOT NULL,
          project_id TEXT REFERENCES items(id) ON DELETE SET NULL DEFERRABLE INITIALLY DEFERRED,
          goal_id TEXT REFERENCES items(id) ON DELETE SET NULL DEFERRABLE INITIALLY DEFERRED,
          start_at TEXT, due_at TEXT, minutes INTEGER NOT NULL, created_at TEXT NOT NULL)''',
        );
        _db.execute('CREATE INDEX items_kind ON items(kind, status)');
        _db.execute('CREATE INDEX items_due ON items(due_at)');
        _db.execute(
          'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
        _db.execute('''CREATE TABLE routine_checks (
          item_id TEXT REFERENCES items(id) ON DELETE CASCADE,
          day TEXT NOT NULL, PRIMARY KEY(item_id, day))''');
        _db.execute('PRAGMA user_version = 1');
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

  List<WorkspaceItem> get items => _db
      .select('SELECT * FROM items ORDER BY created_at DESC, id')
      .map(
        (r) => WorkspaceItem.fromJson({
          'id': r['id'],
          'kind': r['kind'],
          'title': r['title'],
          'body': r['body'],
          'status': r['status'],
          'priority': r['priority'],
          'projectId': r['project_id'],
          'goalId': r['goal_id'],
          'start': r['start_at'],
          'due': r['due_at'],
          'minutes': r['minutes'],
          'created': r['created_at'],
        }),
      )
      .toList();
  void save(WorkspaceItem item) {
    item.validate();
    _db.execute(
      '''INSERT INTO items VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET kind=excluded.kind, title=excluded.title,
      body=excluded.body, status=excluded.status, priority=excluded.priority,
      project_id=excluded.project_id, goal_id=excluded.goal_id,
      start_at=excluded.start_at, due_at=excluded.due_at, minutes=excluded.minutes''',
      [
        item.id,
        item.kind.name,
        item.title.trim(),
        item.body,
        item.status,
        item.priority,
        item.projectId,
        item.goalId,
        item.start?.toUtc().toIso8601String(),
        item.due?.toUtc().toIso8601String(),
        item.minutes,
        item.created.toUtc().toIso8601String(),
      ],
    );
  }

  String? setting(String key) {
    final rows = _db.select('SELECT value FROM settings WHERE key=?', [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  void setSetting(String key, String value) => _db.execute(
    'INSERT INTO settings VALUES (?, ?) ON CONFLICT(key) DO UPDATE SET value=excluded.value',
    [key, value],
  );
  List<Map<String, dynamic>> get checks => _db
      .select('SELECT * FROM routine_checks')
      .map((r) => Map<String, dynamic>.from(r))
      .toList();
  bool checked(String id, String day) => _db.select(
    'SELECT 1 FROM routine_checks WHERE item_id=? AND day=?',
    [id, day],
  ).isNotEmpty;
  void toggleCheck(String id, String day) {
    if (checked(id, day)) {
      _db.execute('DELETE FROM routine_checks WHERE item_id=? AND day=?', [
        id,
        day,
      ]);
    } else {
      _db.execute('INSERT INTO routine_checks VALUES (?, ?)', [id, day]);
    }
  }

  Map<String, dynamic> snapshot() => {
    'format': 'prinxora',
    'version': 1,
    'exportedAt': DateTime.now().toUtc().toIso8601String(),
    'items': items.map((i) => i.toJson()).toList(),
    'settings': {
      for (final row in _db.select('SELECT * FROM settings'))
        row['key'] as String: row['value'],
    },
    'checks': checks,
  };
  static List<WorkspaceItem> validateSnapshot(Map<String, dynamic> data) {
    if (data['format'] != 'prinxora' ||
        data['version'] != 1 ||
        data['items'] is! List ||
        data['settings'] is! Map ||
        data['checks'] is! List) {
      throw const FormatException('Format de sauvegarde Prinxora non reconnu.');
    }
    final result = (data['items'] as List)
        .map((i) => WorkspaceItem.fromJson(Map<String, dynamic>.from(i as Map)))
        .toList();
    final byId = {for (final item in result) item.id: item};
    if (byId.length != result.length) {
      throw const FormatException('Identifiants dupliqués.');
    }
    for (final item in result) {
      if ((item.projectId != null &&
              byId[item.projectId]?.kind != ItemKind.project) ||
          (item.goalId != null && byId[item.goalId]?.kind != ItemKind.goal)) {
        throw const FormatException(
          'Relation vers un projet ou objectif invalide.',
        );
      }
    }
    for (final entry in (data['settings'] as Map).entries) {
      if (entry.key is! String || entry.value is! String) {
        throw const FormatException('Préférences invalides.');
      }
    }
    for (final value in data['checks'] as List) {
      final check = value as Map;
      if (byId[check['item_id']]?.kind != ItemKind.routine ||
          DateTime.tryParse(check['day'] as String) == null) {
        throw const FormatException('Historique de routine invalide.');
      }
    }
    return result;
  }

  void restore(Map<String, dynamic> data) {
    final restored = validateSnapshot(data);
    transaction(() {
      _db.execute('DELETE FROM routine_checks');
      _db.execute('DELETE FROM items');
      _db.execute('DELETE FROM settings');
      for (final item in restored) {
        save(item);
      }
      for (final entry in (data['settings'] as Map).entries) {
        setSetting(entry.key as String, entry.value as String);
      }
      for (final value in data['checks'] as List) {
        final check = value as Map;
        _db.execute('INSERT INTO routine_checks VALUES (?, ?)', [
          check['item_id'],
          check['day'],
        ]);
      }
    });
  }

  String encodeSnapshot() =>
      const JsonEncoder.withIndent('  ').convert(snapshot());
  void close() => _db.close();
}
