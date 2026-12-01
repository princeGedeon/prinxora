import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../workspace/controllers/workspace_controller.dart';

final languageProvider = Provider<String>((ref) {
  final value = ref.watch(
    workspaceControllerProvider.select(
      (s) => s.preferences['language'] ?? 'fr',
    ),
  );
  return appLanguages.containsKey(value) ? value : 'fr';
}, dependencies: [workspaceControllerProvider]);
final languageControllerProvider = Provider<LanguageController>(
  LanguageController.new,
  dependencies: [workspaceControllerProvider],
);

class LanguageController {
  LanguageController(this.ref);
  final Ref ref;
  void select(String code) {
    if (!appLanguages.containsKey(code)) {
      throw const FormatException('Unsupported language');
    }
    ref.read(workspaceControllerProvider.notifier).preference('language', code);
  }
}
