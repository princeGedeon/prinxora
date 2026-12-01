import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../workspace/controllers/workspace_controller.dart';
import '../models/appearance_settings.dart';

final appearanceSettingsProvider = Provider<AppearanceSettings>(
  (ref) => AppearanceSettings.fromPreferences(
    ref.watch(workspaceControllerProvider).preferences,
  ),
  dependencies: [workspaceControllerProvider],
);
final appearanceControllerProvider = Provider<AppearanceController>(
  AppearanceController.new,
  dependencies: [workspaceControllerProvider],
);

class AppearanceController {
  AppearanceController(this.ref);
  final Ref ref;
  void selectPalette(String id) {
    if (!appPalettes.any((p) => p.id == id)) {
      throw const FormatException('Palette inconnue.');
    }
    ref.read(workspaceControllerProvider.notifier).preferences({
      'palette': id,
      'accentColor': '',
    });
  }

  void setMode(String value) {
    if (!['system', 'dark', 'light'].contains(value)) {
      throw const FormatException('Mode d’affichage inconnu.');
    }
    ref.read(workspaceControllerProvider.notifier).preference('theme', value);
  }

  void setAccent(String hex) {
    final value = hex.trim().replaceFirst('#', '').toUpperCase();
    if (value.isNotEmpty && !RegExp(r'^[0-9A-F]{6}$').hasMatch(value)) {
      throw const FormatException(
        'Utilisez six caractères hexadécimaux, par exemple 7861CC.',
      );
    }
    ref
        .read(workspaceControllerProvider.notifier)
        .preference('accentColor', value);
  }

  void reset() => ref.read(workspaceControllerProvider.notifier).preferences({
    'palette': 'prinxora',
    'theme': 'system',
    'accentColor': '',
  });
}
