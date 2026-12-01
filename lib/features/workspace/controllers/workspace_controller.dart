import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../models/workspace_item.dart';
import '../repositories/workspace_repository.dart';

final workspaceControllerProvider =
    NotifierProvider<WorkspaceController, WorkspaceData>(
      WorkspaceController.new,
      dependencies: [workspaceRepositoryProvider],
    );

class WorkspaceController extends Notifier<WorkspaceData> {
  WorkspaceRepository get _repository => ref.read(workspaceRepositoryProvider);
  @override
  WorkspaceData build() => ref.watch(workspaceRepositoryProvider).load();
  List<WorkspaceItem> get items => state.items;
  String get name => setting('name') ?? '';
  String get theme => setting('theme') ?? 'system';
  bool get onboarded => setting('onboarded') == 'true';
  String? setting(String key) => state.preferences[key];
  List<WorkspaceItem> of(ItemKind kind) =>
      items.where((i) => i.kind == kind && i.status != 'archived').toList();
  WorkspaceItem? find(String? id) {
    for (final item in items) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  void reload() {
    state = _repository.load();
  }

  void save(WorkspaceItem item) {
    _repository.save(item);
    reload();
  }

  void batch(List<WorkspaceItem> items) {
    _repository.addAll(items);
    reload();
  }

  void preference(String key, String value) {
    _repository.setPreferences({key: value});
    reload();
  }

  void preferences(Map<String, String> values) {
    _repository.setPreferences(values);
    reload();
  }

  void completeOnboarding(
    String name,
    List<WorkspaceItem> values, {
    Map<String, String> preferences = const {},
  }) {
    _repository.completeOnboarding(name, values, preferences: preferences);
    reload();
  }

  String get todayKey =>
      dayOnly(DateTime.now()).toIso8601String().substring(0, 10);
  bool checked(WorkspaceItem item) =>
      state.checks.contains('${item.id}/$todayKey');
  void toggleRoutine(WorkspaceItem item) {
    _repository.toggleRoutine(item.id, todayKey);
    reload();
  }

  double progress(WorkspaceItem item) {
    final tasks = of(ItemKind.task)
        .where(
          (t) =>
              t.projectId == item.id ||
              t.goalId == item.id ||
              (item.kind == ItemKind.goal &&
                  find(t.projectId)?.goalId == item.id),
        )
        .toList();
    return tasks.isEmpty
        ? (item.done ? 1 : 0)
        : tasks.where((t) => t.done).length / tasks.length;
  }
}
