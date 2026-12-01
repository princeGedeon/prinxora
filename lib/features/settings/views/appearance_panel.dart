import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/components.dart';
import '../../../core/l10n/app_strings.dart';
import '../../workspace/views/workspace_widgets.dart';
import '../controllers/appearance_controller.dart';
import '../models/appearance_settings.dart';

class AppearancePanel extends ConsumerWidget {
  const AppearancePanel({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appearanceSettingsProvider);
    final controller = ref.read(appearanceControllerProvider);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Cinq palettes, votre ambiance'.tr(context),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          const Text(
            'Choisissez une palette complète, puis son mode clair ou sombre. Les inspirations terre, forêt et océan restent sobres : elles ne prétendent pas représenter une esthétique africaine unique.',
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, c) {
              final columns = c.maxWidth >= 900
                  ? 3
                  : c.maxWidth >= 540
                  ? 2
                  : 1;
              final width = (c.maxWidth - (columns - 1) * 12) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: appPalettes.map((palette) {
                  final selected = settings.paletteId == palette.id;
                  final preview = AppTheme.build(
                    Theme.of(context).brightness,
                    appearance: AppearanceSettings(paletteId: palette.id),
                  ).colorScheme;
                  return SizedBox(
                    width: width,
                    child: Semantics(
                      button: true,
                      selected: selected,
                      child: Material(
                        color: preview.surfaceContainerLow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(palette.radius),
                          side: BorderSide(
                            color: selected
                                ? Theme.of(context).colorScheme.primary
                                : preview.outlineVariant,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(palette.radius),
                          onTap: () => perform(
                            context,
                            () => controller.selectPalette(palette.id),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        palette.name,
                                        style: TextStyle(
                                          color: preview.onSurface,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      selected
                                          ? Icons.check_circle
                                          : Icons.circle_outlined,
                                      size: 20,
                                      color: preview.primary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  palette.description,
                                  style: TextStyle(
                                    color: preview.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    for (final color in [
                                      preview.primary,
                                      preview.secondary,
                                      preview.surfaceContainer,
                                      preview.onSurface,
                                    ])
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 8,
                                        ),
                                        child: Container(
                                          width: 23,
                                          height: 23,
                                          decoration: BoxDecoration(
                                            color: color,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: preview.outlineVariant,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          DropdownButtonFormField<String>(
            key: ValueKey(settings.mode),
            initialValue: settings.mode,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Luminosité, indépendante de la palette'.tr(context),
            ),
            items: [
              DropdownMenuItem(
                value: 'system',
                child: Text('Suivre le système'.tr(context)),
              ),
              DropdownMenuItem(
                value: 'light',
                child: Text('Clair'.tr(context)),
              ),
              DropdownMenuItem(
                value: 'dark',
                child: Text('Sombre'.tr(context)),
              ),
            ],
            onChanged: (v) => perform(context, () => controller.setMode(v!)),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const _AccentDialog(),
                ),
                icon: const Icon(Icons.palette_outlined),
                label: Text('Personnaliser l’accent'.tr(context)),
              ),
              TextButton(
                onPressed: () => perform(context, controller.reset),
                child: Text('Réinitialiser l’apparence'.tr(context)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Le choix est enregistré pour ce profil. Les nuances sont adaptées pour conserver des textes et boutons lisibles.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _AccentDialog extends ConsumerStatefulWidget {
  const _AccentDialog();
  @override
  ConsumerState<_AccentDialog> createState() => _AccentDialogState();
}

class _AccentDialogState extends ConsumerState<_AccentDialog> {
  late final TextEditingController input;
  final form = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    final settings = ref.read(appearanceSettingsProvider);
    input = TextEditingController(
      text: (settings.customAccent ?? settings.palette.seed)
          .toRadixString(16)
          .substring(2)
          .toUpperCase(),
    );
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Couleur d’accent'.tr(context)),
    content: SizedBox(
      width: 400,
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: input,
              autofocus: true,
              maxLength: 7,
              decoration: InputDecoration(
                labelText: 'Code hexadécimal'.tr(context),
                hintText: '#7861CC',
              ),
              validator: (v) =>
                  RegExp(r'^#?[0-9a-fA-F]{6}$').hasMatch(v?.trim() ?? '')
                  ? null
                  : 'Six caractères, par exemple #7861CC.',
            ),
            const SizedBox(height: 12),
            const Text(
              'La palette conserve ses fonds et son accent secondaire. Les couleurs de texte sont recalculées pour le contraste.',
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text('Annuler'.tr(context)),
      ),
      FilledButton(
        onPressed: () {
          if (!form.currentState!.validate()) {
            return;
          }
          perform(context, () {
            ref.read(appearanceControllerProvider).setAccent(input.text);
            Navigator.pop(context);
          });
        },
        child: Text('Appliquer'.tr(context)),
      ),
    ],
  );
}
