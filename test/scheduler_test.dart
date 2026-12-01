import 'package:flutter_test/flutter_test.dart';
import 'package:prinxora/features/planning/controllers/scheduler.dart';
import 'package:prinxora/features/workspace/models/workspace_item.dart';

void main() {
  final monday = DateTime(2026, 12, 7);
  final scheduler = Scheduler();
  test('scheduler respects existing events and keeps a 15 minute buffer', () {
    final proposal = scheduler.propose(
      items: [
        WorkspaceItem(
          kind: ItemKind.event,
          title: 'Réunion',
          start: DateTime(2026, 12, 7, 9),
          due: DateTime(2026, 12, 7, 10),
        ),
        WorkspaceItem(kind: ItemKind.task, title: 'Action', minutes: 30),
      ],
      from: monday,
      now: monday,
      startHour: 9,
      availableHours: 6,
    );
    expect(proposal.slots.single.start, DateTime(2026, 12, 7, 10, 15));
  });
  test('scheduler never invents space beyond deadlines or available hours', () {
    final proposal = scheduler.propose(
      items: [
        WorkspaceItem(
          kind: ItemKind.task,
          title: 'Too late',
          due: DateTime(2026, 12, 7, 8),
        ),
        WorkspaceItem(kind: ItemKind.task, title: 'Too long', minutes: 600),
      ],
      from: monday,
      now: monday,
      startHour: 9,
      availableHours: 6,
    );
    expect(proposal.slots, isEmpty);
    expect(proposal.unplaced, 2);
  });
  test('scheduler honors earliest start, skips weekends and keeps pauses', () {
    final friday = DateTime(2026, 12, 11);
    final proposal = scheduler.propose(
      items: [
        WorkspaceItem(kind: ItemKind.task, title: 'A', minutes: 60),
        WorkspaceItem(kind: ItemKind.task, title: 'B', minutes: 60),
      ],
      from: friday,
      now: friday,
      startHour: 9,
      availableHours: 1,
    );
    expect(proposal.slots.first.start, DateTime(2026, 12, 11, 9));
    expect(proposal.slots.last.start, DateTime(2026, 12, 14, 9));
  });
  test('scheduler is idempotent when generated slots are already present', () {
    final task = WorkspaceItem(kind: ItemKind.task, title: 'Action');
    final first = scheduler.propose(
      items: [task],
      from: monday,
      now: monday,
      startHour: 9,
      availableHours: 6,
    );
    final second = scheduler.propose(
      items: [task, ...first.slots],
      from: monday,
      now: monday,
      startHour: 9,
      availableHours: 6,
    );
    expect(first.slots.length, 1);
    expect(second.slots, isEmpty);
  });
  test(
    'scheduler prioritizes high importance and does not change task dates',
    () {
      final low = WorkspaceItem(kind: ItemKind.task, title: 'Low', priority: 0);
      final high = WorkspaceItem(
        kind: ItemKind.task,
        title: 'High',
        priority: 2,
      );
      final before = high.toJson();
      final proposal = scheduler.propose(
        items: [low, high],
        from: monday,
        now: monday,
        startHour: 9,
        availableHours: 6,
      );
      expect(proposal.slots.first.title, 'High');
      expect(high.toJson(), before);
    },
  );
  test('scheduler excludes completed and archived tasks', () {
    final proposal = scheduler.propose(
      items: [
        WorkspaceItem(kind: ItemKind.task, title: 'Done', status: 'done'),
        WorkspaceItem(
          kind: ItemKind.task,
          title: 'Archived',
          status: 'archived',
        ),
      ],
      from: monday,
      now: monday,
      startHour: 9,
      availableHours: 6,
    );
    expect(proposal.slots, isEmpty);
  });
}
