import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/app_identity.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/widgets/async_action.dart';
import '../../../core/widgets/components.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../../workspace/views/workspace_widgets.dart';
import '../controllers/data_transfer_controller.dart';
import '../../profiles/views/profiles_dialog.dart';
import 'appearance_panel.dart';
import 'sounds_panel.dart';
import 'language_panel.dart';
import '../../notifications/views/notifications_panel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);
    final transfer = ref.read(dataTransferControllerProvider);
    void export(String format) => runAction(context, () async {
      final result = await transfer.export(format);
      return result?.message;
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          'Votre espace, vos choix.',
          'Personnalisation, données et état réel des fonctionnalités.',
        ),
        if (ref.watch(profilesEnabledProvider)) ...[
          const Align(
            alignment: Alignment.centerLeft,
            child: ProfilesButton(expanded: true),
          ),
          const SizedBox(height: 20),
        ],
        const LanguagePanel(),
        const SizedBox(height: 20),
        const AppearancePanel(),
        const SizedBox(height: 20),
        const SoundsPanel(),
        const SizedBox(height: 20),
        const NotificationsPanel(),
        const SizedBox(height: 20),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Configuration et disponibilités'.tr(context),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.go('/onboarding'),
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: Text(
                      'Questionnaire de nouveaux projets'.tr(context),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => const AvailabilityDialog(),
                    ),
                    icon: const Icon(Icons.schedule),
                    label: Text('Disponibilités du planning'.tr(context)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Sauvegardes et exports'.tr(context),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              const Text(
                'Sauvegardez régulièrement vers un autre emplacement. Le fichier contient vos textes et préférences en clair : conservez-le dans un endroit privé.',
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton.icon(
                    onPressed: () => export('json'),
                    icon: const Icon(Icons.save_outlined),
                    label: Text('Sauvegarder'.tr(context)),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => runAction(context, () async {
                      final preview = await transfer.selectBackup();
                      if (preview == null || !context.mounted) {
                        return null;
                      }
                      final yes = await confirm(
                        context,
                        'Restaurer ${preview.items.length} éléments ?',
                        'Source : ${preview.sourceProfileName ?? 'sauvegarde sans nom de profil'}.\n'
                            'Destination : ${ref.read(profileIdentityProvider)?.name ?? 'espace actuel'}.\n\n'
                            'Seules les données et préférences du profil de destination seront remplacées. Les autres profils ne changent pas. Une sauvegarde de sécurité sera créée avant le remplacement. Le minuteur sera arrêté.',
                        label: 'Remplacer et restaurer',
                      );
                      if (!yes || !context.mounted) {
                        return null;
                      }
                      final path = await transfer.restore(preview);
                      return 'Restauration terminée. État précédent : $path';
                    }),
                    icon: const Icon(Icons.restore),
                    label: Text('Restaurer'.tr(context)),
                  ),
                  OutlinedButton(
                    onPressed: () => export('csv'),
                    child: Text('Exporter CSV'.tr(context)),
                  ),
                  OutlinedButton(
                    onPressed: () => export('ics'),
                    child: Text('Exporter calendrier .ics'.tr(context)),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SelectableText(
                'Base SQLite : ${ref.watch(databasePathProvider)}',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pièces jointes non encore gérées : aucun fichier externe n’est inclus dans les sauvegardes.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Archives'.tr(context),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (controller.items.every((i) => i.status != 'archived'))
                Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text('Aucun élément archivé.'.tr(context)),
                ),
              ...controller.items
                  .where((i) => i.status == 'archived')
                  .map(
                    (i) => ListTile(
                      title: Text(i.title),
                      subtitle: Text(i.kind.label.tr(context)),
                      trailing: TextButton(
                        onPressed: () => perform(
                          context,
                          () => controller.save(i.withStatus('todo')),
                        ),
                        child: Text('Restaurer'.tr(context)),
                      ),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'À propos de ${AppIdentity.name}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              const Text('Créé par ${AppIdentity.author}'),
              const SizedBox(height: 8),
              const SelectableText(AppIdentity.website),
              const SizedBox(height: 24),
              Text(
                'Ce qui viendra ensuite'.tr(context),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              const Text(
                'Les fonctions ci-dessous ne sont pas encore implémentées. Aucun compte externe n’est connecté et aucune donnée n’est envoyée.',
              ),
              for (final feature in [
                'Récurrences avancées et rappels application fermée',
                'Gantt avec dépendances et liens structurés tâches–créneaux',
                'Connexion Google Calendar et import iCalendar',
                'Intégration Notion : association des bases, import/export puis synchronisation',
                'Doctorat, expériences, réunions et publications',
                'Apprentissage, carrière, financements et rédaction avancée',
                'Champs personnalisés, documents et références bibliographiques',
                'Assistants et automatisations avancées au-delà du mode guidé',
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule_outlined, size: 19),
                  title: Text(feature, style: const TextStyle(fontSize: 13)),
                  subtitle: Text(
                    'À venir'.tr(context),
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class AvailabilityDialog extends ConsumerStatefulWidget {
  const AvailabilityDialog({super.key});
  @override
  ConsumerState<AvailabilityDialog> createState() => _AvailabilityDialogState();
}

class _AvailabilityDialogState extends ConsumerState<AvailabilityDialog> {
  late int hour, hours;
  @override
  void initState() {
    super.initState();
    final c = ref.read(workspaceControllerProvider.notifier);
    hour = (int.tryParse(c.setting('startHour') ?? '') ?? 9).clamp(5, 21);
    hours = (int.tryParse(c.setting('workdayHours') ?? '') ?? 6).clamp(
      1,
      math.min(10, 24 - hour),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Disponibilités du lundi au vendredi'),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<int>(
            initialValue: hour,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Heure de début'),
            items: List.generate(
              17,
              (i) => DropdownMenuItem(value: i + 5, child: Text('${i + 5} h')),
            ),
            onChanged: (v) => setState(() {
              hour = v!;
              hours = hours.clamp(1, math.min(10, 24 - hour));
            }),
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<int>(
            key: ValueKey(hour),
            initialValue: hours,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Plage disponible (heures)',
            ),
            items: List.generate(
              math.min(10, 24 - hour),
              (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1} h')),
            ),
            onChanged: (v) => setState(() => hours = v!),
          ),
          const SizedBox(height: 16),
          const Text(
            'Une marge est conservée entre les séances. Les rendez-vous existants restent prioritaires.',
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () => perform(context, () {
          ref.read(workspaceControllerProvider.notifier).preferences({
            'startHour': '$hour',
            'workdayHours': '$hours',
          });
          Navigator.pop(context);
        }),
        child: const Text('Enregistrer'),
      ),
    ],
  );
}
