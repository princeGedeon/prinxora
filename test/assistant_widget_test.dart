import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prinxora/app/app.dart';
import 'package:prinxora/app/router.dart';
import 'package:prinxora/core/database/local_database.dart';
import 'package:prinxora/core/providers.dart';
import 'package:prinxora/features/assistant/controllers/assistant_controller.dart';
import 'package:prinxora/features/assistant/models/assistant_models.dart';

import 'support/fake_assistant.dart';

void main() {
  setUpAll(() => initializeDateFormatting());
  testWidgets('assistant route and provider dialog fit mobile without a key', (
    tester,
  ) async {
    final db = LocalDatabase(':memory:')..setSetting('onboarded', 'true');
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        aiSecretStoreProvider.overrideWithValue(MemoryAiSecrets()),
      ],
    );
    addTearDown(() {
      container.dispose();
      db.close();
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PrinxoraApp(),
      ),
    );
    container.read(routerProvider).go('/assistant');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final configuration = find.text('Configurer l’IA');
    await tester.ensureVisible(configuration);
    await tester.tap(configuration);
    await tester.pumpAndSettle();
    expect(find.text('Clé API personnelle'), findsOneWidget);
    final dropdown = find.byType(DropdownButtonFormField<AiProvider>);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ollama').last);
    await tester.pumpAndSettle();
    expect(find.text('Clé facultative (Ollama)'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Annuler').last);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
