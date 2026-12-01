import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../services/audio/cue_player.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../models/sound_settings.dart';

final soundSettingsProvider = Provider<SoundSettings>(
  (ref) => SoundSettings.fromPreferences(
    ref.watch(workspaceControllerProvider).preferences,
  ),
  dependencies: [workspaceControllerProvider],
);

final cuePlayerProvider = Provider<CuePlayer>((ref) {
  ref.watch(workspaceRepositoryProvider);
  final player = AssetCuePlayer();
  ref.onDispose(() => unawaited(player.dispose().catchError((Object _) {})));
  return player;
}, dependencies: [workspaceRepositoryProvider]);

final soundControllerProvider = Provider<SoundController>(
  SoundController.new,
  dependencies: [
    soundSettingsProvider,
    cuePlayerProvider,
    workspaceControllerProvider,
  ],
);

class SoundController {
  SoundController(this.ref);
  final Ref ref;
  Future<void> play(FocusCue cue) async {
    final settings = ref.read(soundSettingsProvider);
    if (!settings.enabled || settings.volume == 0) {
      return;
    }
    await ref
        .read(cuePlayerProvider)
        .play(settings.asset(cue), settings.volume);
  }

  void setEnabled(bool value) => ref
      .read(workspaceControllerProvider.notifier)
      .preference('soundEnabled', '$value');
  void setVolume(double value) {
    if (!value.isFinite || value < 0 || value > 1) {
      throw const FormatException('Volume de 0 à 100 % requis.');
    }
    ref
        .read(workspaceControllerProvider.notifier)
        .preference('soundVolume', value.toStringAsFixed(2));
  }

  void setStyle(String value) {
    if (!soundStyles.containsKey(value)) {
      throw const FormatException('Son inconnu.');
    }
    ref
        .read(workspaceControllerProvider.notifier)
        .preference('soundStyle', value);
  }
}
