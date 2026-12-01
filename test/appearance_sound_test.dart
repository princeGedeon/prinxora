import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prinxora/app/theme/app_theme.dart';
import 'package:prinxora/core/database/local_database.dart';
import 'package:prinxora/core/providers.dart';
import 'package:prinxora/features/pomodoro/controllers/focus_controller.dart';
import 'package:prinxora/features/settings/controllers/appearance_controller.dart';
import 'package:prinxora/features/settings/controllers/sound_controller.dart';
import 'package:prinxora/features/settings/models/appearance_settings.dart';
import 'package:prinxora/features/settings/models/sound_settings.dart';
import 'package:prinxora/features/workspace/controllers/workspace_controller.dart';

import 'support/fake_cue_player.dart';

double contrast(Color a, Color b) {
  final first = a.computeLuminance(), second = b.computeLuminance();
  return first > second
      ? (first + .05) / (second + .05)
      : (second + .05) / (first + .05);
}

void main() {
  late LocalDatabase db;
  late ProviderContainer container;
  late FakeCuePlayer player;
  setUp(() {
    db = LocalDatabase(':memory:');
    player = FakeCuePlayer();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        cuePlayerProvider.overrideWithValue(player),
      ],
    );
  });
  tearDown(() {
    container.dispose();
    db.close();
  });
  test('five distinct palettes are available in both light and dark', () {
    expect(appPalettes.length, 5);
    expect(appPalettes.map((p) => p.seed).toSet().length, 5);
    for (final palette in appPalettes) {
      for (final brightness in Brightness.values) {
        final scheme = AppTheme.build(
          brightness,
          appearance: AppearanceSettings(paletteId: palette.id),
        ).colorScheme;
        for (final pair in [
          (scheme.onSurface, scheme.surface),
          (scheme.onSurface, scheme.surfaceContainerLow),
          (scheme.onSurfaceVariant, scheme.surfaceContainerLow),
          (scheme.onPrimary, scheme.primary),
          (scheme.onSecondary, scheme.secondary),
          (scheme.onPrimaryContainer, scheme.primaryContainer),
        ]) {
          expect(
            contrast(pair.$1, pair.$2),
            greaterThanOrEqualTo(4.5),
            reason: '${palette.name} $brightness',
          );
        }
      }
    }
  });
  test('extreme custom accents still produce readable text and buttons', () {
    for (final color in [0xFFFFFFFF, 0xFF000000, 0xFFFFFF00, 0xFF00FFFF]) {
      for (final brightness in Brightness.values) {
        final scheme = AppTheme.build(
          brightness,
          appearance: AppearanceSettings(customAccent: color),
        ).colorScheme;
        expect(
          contrast(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(scheme.onSurface, scheme.surface),
          greaterThanOrEqualTo(4.5),
        );
      }
    }
  });
  test('palette mode and custom accent persist independently', () {
    final controller = container.read(appearanceControllerProvider);
    controller.selectPalette('terre_indigo');
    controller.setMode('dark');
    controller.setAccent('#123ABC');
    final settings = container.read(appearanceSettingsProvider);
    expect(settings.paletteId, 'terre_indigo');
    expect(settings.mode, 'dark');
    expect(settings.customAccent, 0xFF123ABC);
    expect(db.setting('accentColor'), '123ABC');
    controller.selectPalette('neo');
    expect(container.read(appearanceSettingsProvider).customAccent, isNull);
    expect(container.read(appearanceSettingsProvider).mode, 'dark');
    expect(() => controller.setAccent('bad'), throwsFormatException);
  });
  test('appearance reset preserves unrelated user preferences', () {
    container
        .read(workspaceControllerProvider.notifier)
        .preference('name', 'Prince');
    final controller = container.read(appearanceControllerProvider);
    controller.selectPalette('foret_cuivre');
    controller.setMode('dark');
    controller.reset();
    expect(container.read(appearanceSettingsProvider).paletteId, 'prinxora');
    expect(container.read(appearanceSettingsProvider).mode, 'system');
    expect(db.setting('name'), 'Prince');
  });
  test(
    'sound style and volume are applied; silent mode makes no call',
    () async {
      final controller = container.read(soundControllerProvider);
      controller.setStyle('wood');
      controller.setVolume(.25);
      await controller.play(FocusCue.short);
      expect(player.calls.single, ('sounds/wood_short.wav', .25));
      controller.setEnabled(false);
      await controller.play(FocusCue.work);
      expect(player.calls.length, 1);
      controller.setEnabled(true);
      controller.setVolume(0);
      await controller.play(FocusCue.long);
      expect(player.calls.length, 1);
      expect(() => controller.setVolume(double.nan), throwsFormatException);
    },
  );
  test(
    'each completed phase plays its own cue once, not pause or reset',
    () async {
      final focus = container.read(focusControllerProvider.notifier);
      for (final phase in ['work', 'short', 'long']) {
        focus.selectPhase(phase);
        focus.start();
        focus.tick(now: DateTime.now().add(const Duration(hours: 4)));
        focus.tick();
        await Future<void>.delayed(Duration.zero);
        expect(player.calls.last.$1, 'sounds/chime_$phase.wav');
      }
      expect(player.calls.length, 3);
      focus.reset();
      focus.start();
      focus.pause();
      expect(player.calls.length, 3);
    },
  );
  test(
    'audio failure cannot block the next phase or lose its statistics',
    () async {
      player.fail = true;
      final controller = container.read(focusControllerProvider.notifier);
      controller.start();
      controller.tick(now: DateTime.now().add(const Duration(hours: 1)));
      await Future<void>.delayed(Duration.zero);
      final focus = container.read(focusControllerProvider);
      expect(focus.completed, 1);
      expect(focus.phase, 'short');
      expect(focus.running, isFalse);
      expect(focus.error, contains('son'));
    },
  );
  test('all bundled cues are valid non-silent PCM WAV assets', () {
    for (final style in soundStyles.keys) {
      for (final cue in FocusCue.values) {
        final bytes = File('assets/sounds/${style}_${cue.name}.wav')
            .readAsBytesSync();
        final data = ByteData.sublistView(bytes);
        expect(String.fromCharCodes(bytes.take(4)), 'RIFF');
        expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
        expect(data.getUint32(4, Endian.little), bytes.length - 8);
        expect(data.getUint32(24, Endian.little), 22050);
        expect(bytes.skip(44).any((b) => b != 0), isTrue);
      }
    }
  });
}
