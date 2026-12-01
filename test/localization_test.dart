import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prinxora/app/app.dart';
import 'package:prinxora/app/router.dart';
import 'package:prinxora/core/database/local_database.dart';
import 'package:prinxora/core/l10n/app_strings.dart';
import 'package:prinxora/core/providers.dart';
import 'package:prinxora/features/settings/controllers/language_controller.dart';
import 'package:prinxora/features/workspace/controllers/workspace_controller.dart';
import 'package:prinxora/features/workspace/models/workspace_item.dart';

void main() {
  setUpAll(() => initializeDateFormatting());
  test(
    'all UI entries contain translations for English Italian and Spanish',
    () {
      expect(appLanguages.keys.toSet(), {'fr', 'en', 'it', 'es'});
      for (final entry in uiTranslations.entries) {
        expect(entry.value.length, 3, reason: entry.key);
        expect(
          entry.value.every((s) => s.trim().isNotEmpty),
          isTrue,
          reason: entry.key,
        );
        final placeholders = RegExp(r'\{[A-Za-z]+\}')
            .allMatches(entry.key)
            .map((m) => m[0])
            .toSet();
        for (final value in entry.value) {
          expect(
            RegExp(r'\{[A-Za-z]+\}').allMatches(value).map((m) => m[0]).toSet(),
            placeholders,
            reason: entry.key,
          );
        }
      }
    },
  );
  test(
    'translated template preserves names and does not rewrite user content',
    () {
      const english = AppStrings(Locale('en'));
      expect(
        english.text('Bonjour, {name}.', {'name': 'Objectifs 🧪'}),
        'Hello, Objectifs 🧪.',
      );
      expect(english.text('Mon titre libre'), 'Mon titre libre');
      expect(const AppStrings(Locale('it')).text('Enregistrer'), 'Salva');
      expect(const AppStrings(Locale('es')).text('Paramètres'), 'Ajustes');
    },
  );
  testWidgets(
    'language switches main UI and persists without changing stored task titles',
    (tester) async {
      final db = LocalDatabase(':memory:')..setSetting('onboarded', 'true');
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(() {
        container.dispose();
        db.close();
      });
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      container
          .read(workspaceControllerProvider.notifier)
          .save(WorkspaceItem(kind: ItemKind.task, title: 'Paramètres'));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const PrinxoraApp(),
        ),
      );
      for (final item in [
        ('en', 'Settings', 'Create · task'),
        ('it', 'Impostazioni', 'Crea · attività'),
        ('es', 'Ajustes', 'Crear · tarea'),
        ('fr', 'Paramètres', 'Créer · tâche'),
      ]) {
        container.read(languageControllerProvider).select(item.$1);
        await tester.pumpAndSettle();
        expect(find.widgetWithText(ListTile, item.$2), findsWidgets);
        expect(find.text(item.$3), findsOneWidget);
        expect(db.setting('language'), item.$1);
        expect(
          container.read(workspaceControllerProvider).items.single.title,
          'Paramètres',
        );
        container.read(routerProvider).go('/settings');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: item.$1);
        container.read(routerProvider).go('/');
        await tester.pumpAndSettle();
      }
      expect(
        () => container.read(languageControllerProvider).select('unknown'),
        throwsFormatException,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
