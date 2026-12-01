import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prinxora/core/database/local_database.dart';
import 'package:prinxora/core/providers.dart';
import 'package:prinxora/services/exports/export_formats.dart';
import 'package:prinxora/features/workspace/models/workspace_item.dart';
import 'package:prinxora/features/workspace/controllers/workspace_controller.dart';
import 'package:prinxora/features/pomodoro/controllers/focus_controller.dart';
import 'package:prinxora/features/onboarding/controllers/proposal_builder.dart';
import 'package:prinxora/features/settings/controllers/sound_controller.dart';

import 'support/fake_cue_player.dart';

void main() {
  test('onboarding links only unambiguous explicit entries', () {
    final proposal = buildProposal(
      goals: 'Finir le doctorat',
      projects: 'Article',
      tasks: '- Lire\n• Écrire',
      context: 'Libre le soir',
    );
    expect(proposal.length, 5);
    final project = proposal.firstWhere((i) => i.kind == ItemKind.project);
    expect(project.goalId, proposal.first.id);
    expect(
      proposal
          .where((i) => i.kind == ItemKind.task)
          .every((i) => i.projectId == project.id),
      isTrue,
    );
    expect(proposal.every((i) => i.due == null), isTrue);
    final ambiguous = buildProposal(
      goals: 'A\nB',
      projects: 'P1\nP2',
      tasks: 'T',
      context: '',
    );
    expect(
      ambiguous.every((i) => i.projectId == null && i.goalId == null),
      isTrue,
    );
  });
  test(
    'validation rejects blank titles, invalid durations and reversed dates',
    () {
      expect(
        () => WorkspaceItem(kind: ItemKind.task, title: ' ').validate(),
        throwsFormatException,
      );
      expect(
        () => WorkspaceItem(
          kind: ItemKind.task,
          title: 'T',
          minutes: 0,
        ).validate(),
        throwsFormatException,
      );
      expect(
        () => WorkspaceItem(
          kind: ItemKind.task,
          title: 'T',
          start: DateTime(2026, 2),
          due: DateTime(2026, 1),
        ).validate(),
        throwsFormatException,
      );
    },
  );
  test('calendar distinguishes deadlines (VTODO) and time slots (VEVENT)', () {
    final text = calendarExport([
      WorkspaceItem(
        kind: ItemKind.task,
        title: 'Échéance',
        due: DateTime.utc(2026, 12, 4, 12),
      ),
      WorkspaceItem(
        kind: ItemKind.event,
        title: 'Séance',
        start: DateTime.utc(2026, 12, 3, 10),
        minutes: 25,
      ),
      WorkspaceItem(kind: ItemKind.task, title: 'Sans date'),
    ]);
    expect(text, contains('BEGIN:VTODO\r\n'));
    expect(text, contains('DUE:20261204T120000Z'));
    expect(text, contains('DTEND:20261203T102500Z'));
    expect(text, isNot(contains('SUMMARY:Sans date')));
  });
  test('calendar escapes user content and folds long Unicode lines', () {
    final text = calendarExport([
      WorkspaceItem(
        kind: ItemKind.event,
        title: 'Recherche, réunion; ${List.filled(90, '🧪').join()}',
        body: 'A\nB',
        start: DateTime.utc(2026),
      ),
    ]);
    expect(text, contains(r'Recherche\, réunion\;'));
    expect(text, contains(r'DESCRIPTION:A\nB'));
    expect(
      text.split('\r\n').every((line) => utf8.encode(line).length <= 75),
      isTrue,
    );
  });
  test('CSV escapes quotes and neutralizes spreadsheet formulas', () {
    final csv = csvExport([
      WorkspaceItem(kind: ItemKind.note, title: '=CMD("test")', body: 'A;B\nC'),
    ]);
    expect(csv, contains('"\'=CMD(""test"")"'));
    expect(csv, contains('"A;B\nC"'));
  });
  group('store', () {
    late LocalDatabase db;
    late WorkspaceController store;
    late ProviderContainer container;
    setUp(() {
      db = LocalDatabase(':memory:');
      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          cuePlayerProvider.overrideWithValue(FakeCuePlayer()),
        ],
      );
      store = container.read(workspaceControllerProvider.notifier);
    });
    tearDown(() {
      container.dispose();
      db.close();
    });
    test('progress counts tasks once through shared goal and project', () {
      final goal = WorkspaceItem(kind: ItemKind.goal, title: 'G');
      final project = WorkspaceItem(
        kind: ItemKind.project,
        title: 'P',
        goalId: goal.id,
      );
      store.batch([
        goal,
        project,
        WorkspaceItem(
          kind: ItemKind.task,
          title: 'T1',
          projectId: project.id,
          goalId: goal.id,
          status: 'done',
        ),
        WorkspaceItem(kind: ItemKind.task, title: 'T2', projectId: project.id),
      ]);
      expect(store.progress(goal), .5);
      expect(store.progress(project), .5);
    });
    test('routine check is reversible and date scoped', () {
      final routine = WorkspaceItem(kind: ItemKind.routine, title: 'R');
      store.save(routine);
      store.toggleRoutine(routine);
      expect(store.checked(routine), isTrue);
      store.toggleRoutine(routine);
      expect(store.checked(routine), isFalse);
    });
    test('expired focus phase completes once and waits before break', () {
      final controller = container.read(focusControllerProvider.notifier);
      controller.start();
      controller.tick(now: DateTime.now().add(const Duration(minutes: 26)));
      controller.tick();
      final state = container.read(focusControllerProvider);
      expect(state.completed, 1);
      expect(state.phase, 'short');
      expect(state.running, isFalse);
      expect(state.remaining, 5 * 60);
      expect(state.focusSeconds, 25 * 60);
    });
    test('focus deadline survives store recreation', () {
      container.read(focusControllerProvider.notifier).start();
      final deadline = container.read(focusControllerProvider).deadline;
      container.invalidate(focusControllerProvider);
      expect(container.read(focusControllerProvider).deadline, deadline);
      expect(container.read(focusControllerProvider).running, isTrue);
      container.read(focusControllerProvider.notifier).pause();
      expect(container.read(focusControllerProvider).running, isFalse);
    });
    test('invalid batch leaves previous state intact', () {
      store.save(WorkspaceItem(kind: ItemKind.note, title: 'Existing'));
      expect(
        () => store.batch([
          WorkspaceItem(kind: ItemKind.task, title: 'T', projectId: 'missing'),
        ]),
        throwsFormatException,
      );
      expect(store.items.single.title, 'Existing');
    });
  });
}
