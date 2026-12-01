import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prinxora/app/app.dart';
import 'package:prinxora/app/router.dart';
import 'package:prinxora/core/database/local_database.dart';
import 'package:prinxora/core/providers.dart';
import 'package:prinxora/features/settings/controllers/appearance_controller.dart';
import 'package:prinxora/features/settings/controllers/sound_controller.dart';
import 'package:prinxora/features/settings/models/appearance_settings.dart';

import 'support/fake_cue_player.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));
  testWidgets('all five palettes render in both modes on a small screen', (
    tester,
  ) async {
    final db = LocalDatabase(':memory:')..setSetting('onboarded', 'true');
    final player = FakeCuePlayer();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        cuePlayerProvider.overrideWithValue(player),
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
    container.read(routerProvider).go('/settings');
    await tester.pumpAndSettle();
    for (final palette in appPalettes) {
      for (final mode in ['light', 'dark']) {
        container.read(appearanceControllerProvider).setMode(mode);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(palette.name));
        await tester.tap(find.text(palette.name));
        await tester.pumpAndSettle();
        expect(
          container.read(appearanceSettingsProvider).paletteId,
          palette.id,
        );
        expect(tester.takeException(), isNull, reason: '${palette.id}/$mode');
      }
    }
    await tester.ensureVisible(find.text('Tester le son'));
    await tester.tap(find.text('Tester le son'));
    await tester.pumpAndSettle();
    expect(player.calls.length, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
