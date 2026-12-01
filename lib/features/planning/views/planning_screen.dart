import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_action.dart';
import '../../../core/widgets/components.dart';
import '../../../core/l10n/app_strings.dart';
import '../../settings/controllers/data_transfer_controller.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../../workspace/views/item_editor.dart';
import '../../workspace/views/workspace_widgets.dart';
import '../controllers/scheduler.dart';

class PlanningScreen extends ConsumerStatefulWidget {
  const PlanningScreen({super.key});
  @override
  ConsumerState<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends ConsumerState<PlanningScreen> {
  DateTime date = dayOnly(DateTime.now());
  String view = 'week';
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);
    final start = view == 'month'
        ? DateTime(date.year, date.month, 1)
        : view == 'week'
        ? date.subtract(Duration(days: date.weekday - 1))
        : date;
    final days = view == 'month'
        ? DateTime(start.year, start.month + 1, 0).day
        : view == 'week'
        ? 7
        : 1;
    final scheduled = data.items.where(
      (i) =>
          i.status != 'archived' &&
          (i.kind == ItemKind.event || i.kind == ItemKind.task),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          'Du temps pour l’essentiel.',
          'Une échéance n’est pas une réservation de temps. Les créneaux restent distincts des tâches.',
          action: AddItemButton(ItemKind.event),
        ),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'day', label: Text('Jour'.tr(context))),
                ButtonSegment(
                  value: 'week',
                  label: Text('Semaine'.tr(context)),
                ),
                ButtonSegment(value: 'month', label: Text('Mois'.tr(context))),
              ],
              selected: {view},
              onSelectionChanged: (v) => setState(() => view = v.first),
            ),
            IconButton(
              tooltip: 'Période précédente',
              onPressed: () => changeDate(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Text(dateLabel(date)),
            IconButton(
              tooltip: 'Période suivante',
              onPressed: () => changeDate(1),
              icon: const Icon(Icons.chevron_right),
            ),
            TextButton(
              onPressed: () => setState(() => date = dayOnly(DateTime.now())),
              child: Text('Aujourd’hui'.tr(context)),
            ),
            OutlinedButton.icon(
              onPressed: propose,
              icon: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: Text('Proposer des créneaux'.tr(context)),
            ),
            TextButton.icon(
              onPressed: () => runAction(context, () async {
                final path = await ref
                    .read(dataTransferControllerProvider)
                    .export('ics');
                return path?.message;
              }),
              icon: const Icon(Icons.file_download_outlined, size: 18),
              label: Text('Exporter .ics'.tr(context)),
            ),
          ],
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, c) {
            final columns = view == 'day'
                ? 1
                : c.maxWidth >= 950
                ? 7
                : c.maxWidth >= 550
                ? 3
                : 1;
            final width = (c.maxWidth - (columns - 1) * 10) / columns;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(days, (index) {
                final day = DateTime(
                  start.year,
                  start.month,
                  start.day + index,
                );
                final entries =
                    scheduled
                        .where(
                          (i) => i.kind == ItemKind.event
                              ? (i.start != null && dayOnly(i.start!) == day)
                              : (i.due != null && dayOnly(i.due!) == day),
                        )
                        .toList()
                      ..sort(
                        (a, b) =>
                            (a.start ?? a.due!).compareTo(b.start ?? b.due!),
                      );
                return SizedBox(
                  width: width,
                  child: Panel(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          DateFormat(
                            'EEE d',
                            Localizations.localeOf(context).toString(),
                          ).format(day),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: day == dayOnly(DateTime.now())
                                ? Theme.of(context).colorScheme.primary
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...entries.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Material(
                              color: item.kind == ItemKind.task
                                  ? Theme.of(context)
                                        .colorScheme
                                        .surfaceContainer
                                  : Theme.of(context)
                                        .colorScheme
                                        .primaryContainer,
                              borderRadius: BorderRadius.circular(7),
                              child: InkWell(
                                onTap: () => editItem(
                                  context,
                                  controller,
                                  item.kind,
                                  item: item,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.kind == ItemKind.event
                                            ? timeLabel(item.start!)
                                            : 'Échéance',
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        item.title,
                                        maxLines: view == 'day' ? 5 : 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (entries.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 22),
                            child: Text(
                              'Libre',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        IconButton(
                          tooltip: 'Ajouter un créneau',
                          onPressed: () => editItem(
                            context,
                            controller,
                            ItemKind.event,
                            start: DateTime(day.year, day.month, day.day, 9),
                          ),
                          icon: const Icon(Icons.add, size: 17),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            );
          },
        ),
        const SizedBox(height: 20),
        const Text(
          'Google Calendar : connexion à venir. L’export .ics permet un transfert manuel. Les tâches sont exportées comme VTODO ; leur affichage dépend du calendrier destinataire.',
        ),
      ],
    );
  }

  void changeDate(int direction) => setState(() {
    date = view == 'month'
        ? DateTime(date.year, date.month + direction, 1)
        : date.add(Duration(days: direction * (view == 'week' ? 7 : 1)));
  });
  Future<void> propose() async {
    final controller = ref.read(workspaceControllerProvider.notifier);
    try {
      final hour = (int.tryParse(controller.setting('startHour') ?? '') ?? 9)
          .clamp(0, 23);
      final hours =
          (int.tryParse(controller.setting('workdayHours') ?? '') ?? 6).clamp(
            1,
            24 - hour,
          );
      final proposal = Scheduler().propose(
        items: controller.items,
        from: date,
        now: DateTime.now(),
        startHour: hour,
        availableHours: hours,
      );
      final approved = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Proposition de planning'),
          content: SizedBox(
            width: 580,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '7 jours à partir du ${dateLabel(date)}, lundi–vendredi, $hour h–${hour + hours} h. Priorité haute d’abord, puis échéance. Aucun chevauchement, marges de 15 minutes. Réglages dans Paramètres.',
                  ),
                  const SizedBox(height: 14),
                  if (proposal.slots.isEmpty)
                    const Text(
                      'Aucun créneau possible. Vérifiez la période, les disponibilités et les échéances.',
                    ),
                  ...proposal.slots.map(
                    (e) => ListTile(
                      title: Text(e.title),
                      subtitle: Text(
                        '${dateLabel(e.start)} à ${timeLabel(e.start!)} · ${e.minutes} min',
                      ),
                    ),
                  ),
                  Text(
                    '${proposal.unplaced} tâche(s) non placée(s) ou déjà planifiée(s). Les échéances ne sont pas modifiées.',
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            if (proposal.slots.isNotEmpty)
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Ajouter ces créneaux'),
              ),
          ],
        ),
      );
      if (approved == true && mounted) {
        perform(context, () => controller.batch(proposal.slots));
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Planning non généré : $e');
      }
    }
  }
}
