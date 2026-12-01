import '../../workspace/models/workspace_item.dart';

/// Deterministic proposal: explicit entries only, never semantic AI extraction.
List<WorkspaceItem> buildProposal({
  required String goals,
  required String projects,
  required String tasks,
  required String context,
  List<String> routines = const [],
}) {
  List<String> lines(String text) => text
      .split('\n')
      .map((s) => s.replaceFirst(RegExp(r'^\s*[-•]\s*'), '').trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final goalItems = lines(goals)
      .map((s) => WorkspaceItem(kind: ItemKind.goal, title: s))
      .toList();
  final projectItems = lines(projects)
      .map(
        (s) => WorkspaceItem(
          kind: ItemKind.project,
          title: s,
          goalId: goalItems.length == 1 ? goalItems.single.id : null,
        ),
      )
      .toList();
  return [
    ...routines.map(
      (title) => WorkspaceItem(kind: ItemKind.routine, title: title),
    ),
    ...goalItems,
    ...projectItems,
    ...lines(tasks).map(
      (s) => WorkspaceItem(
        kind: ItemKind.task,
        title: s,
        projectId: projectItems.length == 1 ? projectItems.single.id : null,
      ),
    ),
    if (context.trim().isNotEmpty)
      WorkspaceItem(
        kind: ItemKind.note,
        title: 'Mon contexte et mes disponibilités',
        body: context.trim(),
      ),
  ];
}
