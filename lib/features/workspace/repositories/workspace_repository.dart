import '../../../core/database/local_database.dart';
import '../models/workspace_item.dart';

class WorkspaceData {
  WorkspaceData({
    required List<WorkspaceItem> items,
    required Map<String, String> preferences,
    required Set<String> checks,
  }) : items = List.unmodifiable(items),
       preferences = Map.unmodifiable(preferences),
       checks = Set.unmodifiable(checks);
  final List<WorkspaceItem> items;
  final Map<String, String> preferences;
  final Set<String> checks;
}

class WorkspaceRepository {
  WorkspaceRepository(this._database);
  final LocalDatabase _database;

  WorkspaceData load() {
    final snapshot = _database.snapshot();
    return WorkspaceData(
      items: _database.items,
      preferences: Map<String, String>.from(snapshot['settings'] as Map),
      checks: _database.checks
          .map((c) => '${c['item_id']}/${c['day']}')
          .toSet(),
    );
  }

  void save(WorkspaceItem item) {
    _validateBatch([item], replaceExisting: true);
    _database.save(item);
  }

  void addAll(List<WorkspaceItem> items) {
    _validateBatch(items);
    _database.transaction(() {
      for (final item in items) {
        _database.save(item);
      }
    });
  }

  void _validateBatch(
    List<WorkspaceItem> values, {
    bool replaceExisting = false,
  }) {
    final snapshot = _database.snapshot();
    final ids = values.map((i) => i.id).toSet();
    snapshot['items'] = [
      ..._database.items
          .where((i) => !replaceExisting || !ids.contains(i.id))
          .map((i) => i.toJson()),
      ...values.map((i) => i.toJson()),
    ];
    LocalDatabase.validateSnapshot(snapshot);
  }

  void setPreferences(Map<String, String> values) => _database.transaction(() {
    for (final entry in values.entries) {
      _database.setSetting(entry.key, entry.value);
    }
  });
  void completeOnboarding(
    String name,
    List<WorkspaceItem> values, {
    Map<String, String> preferences = const {},
  }) {
    _validateBatch(values);
    _database.transaction(() {
      for (final item in values) {
        _database.save(item);
      }
      _database.setSetting('name', name);
      _database.setSetting('onboarded', 'true');
      for (final entry in preferences.entries) {
        _database.setSetting(entry.key, entry.value);
      }
    });
  }

  String? preference(String key) => _database.setting(key);
  void toggleRoutine(String id, String day) => _database.toggleCheck(id, day);
}
