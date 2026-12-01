import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/widgets/components.dart';
import '../../workspace/views/workspace_widgets.dart';
import '../controllers/language_controller.dart';

class LanguagePanel extends ConsumerWidget {
  const LanguagePanel({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey(ref.watch(languageProvider)),
          initialValue: ref.watch(languageProvider),
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Langue de l’application'.tr(context),
          ),
          items: appLanguages.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: (v) => perform(
            context,
            () => ref.read(languageControllerProvider).select(v!),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'La langue est enregistrée pour ce profil. Vos titres et notes ne sont pas traduits.'
              .tr(context),
        ),
      ],
    ),
  );
}
