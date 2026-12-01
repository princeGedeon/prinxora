import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prinxora/app/app.dart';
import 'package:prinxora/app/profile_host.dart';
import 'package:prinxora/core/providers.dart';
import 'package:prinxora/features/profiles/controllers/profiles_controller.dart';
import 'package:prinxora/features/profiles/repositories/profiles_repository.dart';
import 'package:prinxora/features/pomodoro/controllers/focus_controller.dart';
import 'package:prinxora/features/workspace/controllers/workspace_controller.dart';
import 'package:prinxora/features/workspace/models/workspace_item.dart';

void main() {
  late Directory directory;
  late ProfilesRepository repository;
  late ProviderContainer root;
  setUpAll(() => initializeDateFormatting('fr_FR'));
  setUp(() {
    directory = Directory.systemTemp.createTempSync('prinxora-profile-ui-');
    repository = ProfilesRepository(directory.path);
    final session = repository.openSession('default');
    session.database.setSetting('onboarded', 'true');
    session.close();
    root = ProviderContainer(
      overrides: [
        profilesRepositoryProvider.overrideWithValue(repository),
        profilesEnabledProvider.overrideWithValue(true),
      ],
    );
  });
  tearDown(() {
    root.dispose();
    repository.close();
    directory.deleteSync(recursive: true);
  });
  ProviderContainer inner(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(PrinxoraApp)));
  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: root, child: const ProfileHost()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openProfiles(WidgetTester tester) async {
    await tester.tap(find.byTooltip(RegExp('Changer de profil')));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'switching scopes isolates tasks theme and onboarding and can return',
    (tester) async {
      await start(tester);
      final a = inner(tester).read(workspaceControllerProvider.notifier);
      a.save(WorkspaceItem(kind: ItemKind.task, title: 'Seulement personnel'));
      a.preference('theme', 'dark');
      await tester.pumpAndSettle();
      final profile = root
          .read(profilesControllerProvider.notifier)
          .create('Recherche', 0xFF247E6C, 'science');
      await tester.pumpAndSettle();
      await openProfiles(tester);
      await tester.tap(find.text('Recherche'));
      await tester.pumpAndSettle();
      expect(find.text('Un espace qui part de vous.'), findsOneWidget);
      final b = inner(tester).read(workspaceControllerProvider.notifier);
      expect(b.items, isEmpty);
      expect(b.theme, 'system');
      expect(root.read(profilesControllerProvider).activeId, profile.id);
      await tester.ensureVisible(find.text('Configurer plus tard'));
      await tester.tap(find.text('Configurer plus tard'));
      await tester.pumpAndSettle();
      b.save(WorkspaceItem(kind: ItemKind.task, title: 'Seulement recherche'));
      await tester.pumpAndSettle();
      await openProfiles(tester);
      await tester.tap(find.text('Mon espace'));
      await tester.pumpAndSettle();
      final returned = inner(tester).read(workspaceControllerProvider.notifier);
      expect(returned.of(ItemKind.task).single.title, 'Seulement personnel');
      expect(returned.theme, 'dark');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
  testWidgets('switch prompts for a running Pomodoro and persists its pause', (
    tester,
  ) async {
    await start(tester);
    root
        .read(profilesControllerProvider.notifier)
        .create('Travail', 0xFF315EAB, 'work');
    inner(tester).read(focusControllerProvider.notifier).start();
    await tester.pump();
    await openProfiles(tester);
    await tester.tap(find.text('Travail'));
    await tester.pumpAndSettle();
    expect(find.text('Mettre le Pomodoro en pause ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(root.read(profilesControllerProvider).activeId, 'default');
    await tester.tap(find.text('Travail'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mettre en pause et changer'));
    await tester.pumpAndSettle();
    expect(inner(tester).read(focusControllerProvider).running, isFalse);
    await openProfiles(tester);
    await tester.tap(find.text('Mon espace'));
    await tester.pumpAndSettle();
    expect(inner(tester).read(focusControllerProvider).running, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
  testWidgets(
    'renaming the active profile keeps its existing workspace scope',
    (tester) async {
      await start(tester);
      final controller = inner(tester)
          .read(workspaceControllerProvider.notifier);
      controller.save(
        WorkspaceItem(kind: ItemKind.task, title: 'Ne pas perdre'),
      );
      await tester.pumpAndSettle();
      await openProfiles(tester);
      await tester.tap(find.byTooltip('Options de Mon espace'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nom, avatar et couleur'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nom du profil'),
        'Personnel',
      );
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(root.read(profilesControllerProvider).active.name, 'Personnel');
      expect(
        identical(
          inner(tester).read(workspaceControllerProvider.notifier),
          controller,
        ),
        isTrue,
      );
      expect(controller.of(ItemKind.task).single.title, 'Ne pas perdre');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
  testWidgets('create and switch to a new profile through the mobile dialog', (
    tester,
  ) async {
    await start(tester);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    await openProfiles(tester);
    await tester.ensureVisible(find.text('Créer un profil'));
    await tester.tap(find.text('Créer un profil'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nom du profil'),
      'Études',
    );
    await tester.tap(find.byTooltip('Couleur 2'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Enregistrer'));
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(root.read(profilesControllerProvider).available.length, 2);
    await tester.ensureVisible(find.text('Études'));
    await tester.tap(find.text('Études'));
    await tester.pumpAndSettle();
    expect(find.text('Un espace qui part de vous.'), findsOneWidget);
    expect(
      inner(tester).read(workspaceControllerProvider.notifier).items,
      isEmpty,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
  test(
    'file activity guard blocks profile switching until IO completes',
    () async {
      final profile = root
          .read(profilesControllerProvider.notifier)
          .create('Recherche', 0xFF247E6C, 'science');
      final completer = Completer<void>();
      final operation = root
          .read(sessionActivityProvider)
          .protect(() => completer.future);
      expect(
        () =>
            root.read(profilesControllerProvider.notifier).switchTo(profile.id),
        throwsStateError,
      );
      completer.complete();
      await operation;
      root.read(profilesControllerProvider.notifier).switchTo(profile.id);
      expect(root.read(profilesControllerProvider).activeId, profile.id);
    },
  );
}
