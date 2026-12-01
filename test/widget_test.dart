import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prinxora/core/database/local_database.dart';
import 'package:prinxora/core/providers.dart';
import 'package:prinxora/features/workspace/models/workspace_item.dart';
import 'package:prinxora/features/workspace/controllers/workspace_controller.dart';
import 'package:prinxora/app/app.dart';
import 'package:prinxora/app/router.dart';

void main() {
  late LocalDatabase db;
  late WorkspaceController store;
  late ProviderContainer container;
  Widget app() => UncontrolledProviderScope(
    container: container,
    child: const PrinxoraApp(),
  );
  setUpAll(() => initializeDateFormatting('fr_FR'));
  setUp(() {
    db = LocalDatabase(':memory:');
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    store = container.read(workspaceControllerProvider.notifier);
  });
  tearDown(() {
    container.dispose();
    db.close();
  });

  testWidgets('onboarding can be skipped without creating sample data', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Un espace qui part de vous.'), findsOneWidget);
    await tester.ensureVisible(find.text('Configurer plus tard'));
    await tester.tap(find.text('Configurer plus tard'));
    await tester.pumpAndSettle();
    expect(store.onboarded, isTrue);
    expect(store.items, isEmpty);
    expect(find.text('Faites de la place à vos ambitions.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('desktop creates a real task and switches through all views', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    store.preference('onboarded', 'true');
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Créer · tâche'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Titre'),
      'Tester Prinxora',
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    final dialogError = tester.takeException();
    expect(
      dialogError,
      isNull,
      reason: dialogError is FlutterError
          ? dialogError.diagnostics.map((d) => d.toStringDeep()).join('\n')
          : 'Task editor',
    );
    expect(store.of(ItemKind.task).single.title, 'Tester Prinxora');
    for (final label in [
      'Tâches',
      'Planning',
      'Routines',
      'Concentration',
      'Notes & connaissances',
      'Liens entre éléments',
      'Bilans',
      'Paramètres',
      'Objectifs',
      'Projets',
    ]) {
      final nav = find.widgetWithText(ListTile, label).first;
      await tester.ensureVisible(nav);
      await tester.tap(nav);
      await tester.pumpAndSettle();
      final error = tester.takeException();
      expect(
        error,
        isNull,
        reason: error is FlutterError
            ? '$label\n${error.diagnostics.map((d) => d.toStringDeep()).join('\n')}'
            : label,
      );
    }
  });
  testWidgets('small mobile viewport has no layout overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    store.preference('onboarded', 'true');
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byTooltip('Navigation'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'all leaf routes fit mobile width with real linked data and dark theme',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      store.preferences({'onboarded': 'true', 'theme': 'dark'});
      final goal = WorkspaceItem(
        kind: ItemKind.goal,
        title: 'Un objectif de recherche',
      );
      final project = WorkspaceItem(
        kind: ItemKind.project,
        title: 'Un projet avec plusieurs liens',
        goalId: goal.id,
      );
      store.batch([
        goal,
        project,
        WorkspaceItem(
          kind: ItemKind.task,
          title: 'Une tâche avec un titre suffisamment long pour passer sur plusieurs lignes',
          projectId: project.id,
        ),
        WorkspaceItem(
          kind: ItemKind.note,
          title: 'Compte rendu',
          body: 'Notes de recherche',
          projectId: project.id,
        ),
        WorkspaceItem(kind: ItemKind.routine, title: 'Lecture'),
      ]);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      for (final path in [
        '/goals',
        '/projects',
        '/tasks',
        '/planning',
        '/routines',
        '/focus',
        '/notes',
        '/relations',
        '/reviews',
        '/settings',
      ]) {
        container.read(routerProvider).go(path);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: path);
      }
    },
  );
}
