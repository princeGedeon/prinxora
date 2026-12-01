import '../../workspace/models/workspace_item.dart';

class ScheduleProposal {
  const ScheduleProposal(this.slots, this.unplaced);
  final List<WorkspaceItem> slots;
  final int unplaced;
}

/// Pure deterministic scheduling. Deadline != a calendar reservation.
class Scheduler {
  ScheduleProposal propose({
    required List<WorkspaceItem> items,
    required DateTime from,
    required DateTime now,
    required int startHour,
    required int availableHours,
  }) {
    if (startHour < 0 ||
        startHour > 23 ||
        availableHours < 1 ||
        startHour + availableHours > 24) {
      throw const FormatException('Disponibilités invalides.');
    }
    final pending =
        items
            .where(
              (i) =>
                  i.kind == ItemKind.task && !i.done && i.status != 'archived',
            )
            .toList()
          ..sort((a, b) {
            final p = b.priority.compareTo(a.priority);
            return p != 0
                ? p
                : (a.due ?? DateTime(2200)).compareTo(b.due ?? DateTime(2200));
          });
    final existing = items
        .where((i) => i.kind == ItemKind.event && i.status != 'archived')
        .toList();
    final proposals = <WorkspaceItem>[];
    for (final task in pending) {
      if (existing.any((e) => e.body.contains('[task:${task.id}]'))) {
        continue;
      }
      var placed = false;
      for (var d = 0; d < 7 && !placed; d++) {
        final day = DateTime(from.year, from.month, from.day + d);
        if (day.weekday > 5) {
          continue;
        }
        final limit = DateTime(
          day.year,
          day.month,
          day.day,
          startHour + availableHours,
        );
        var cursor = DateTime(day.year, day.month, day.day, startHour);
        while (!cursor.add(Duration(minutes: task.minutes)).isAfter(limit)) {
          final end = cursor.add(Duration(minutes: task.minutes));
          final conflict = [...existing, ...proposals].any(
            (e) =>
                e.start != null &&
                cursor.isBefore(
                  (e.due ?? e.start!.add(Duration(minutes: e.minutes))).add(
                    const Duration(minutes: 15),
                  ),
                ) &&
                end.add(const Duration(minutes: 15)).isAfter(e.start!),
          );
          if (!cursor.isBefore(now) &&
              (task.start == null || !cursor.isBefore(task.start!)) &&
              (task.due == null || !end.isAfter(task.due!)) &&
              !conflict) {
            proposals.add(
              WorkspaceItem(
                kind: ItemKind.event,
                title: task.title,
                start: cursor,
                due: end,
                minutes: task.minutes,
                projectId: task.projectId,
                goalId: task.goalId,
                body: 'Séance proposée pour ${task.title}.\n[task:${task.id}]',
              ),
            );
            placed = true;
            break;
          }
          cursor = cursor.add(const Duration(minutes: 15));
        }
      }
    }
    return ScheduleProposal(proposals, pending.length - proposals.length);
  }
}
