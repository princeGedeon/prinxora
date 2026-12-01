import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import '../../../core/l10n/app_strings.dart';
import '../../pomodoro/controllers/focus_controller.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../../workspace/views/item_editor.dart';
import '../../workspace/views/workspace_widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(workspaceControllerProvider);
    final store = ref.read(workspaceControllerProvider.notifier);
    final focus = ref.watch(focusControllerProvider);
    final active = store.of(ItemKind.task).where((t) => !t.done).toList()
      ..sort((a, b) {
        final p = b.priority.compareTo(a.priority);
        return p != 0
            ? p
            : (a.due ?? DateTime(2200)).compareTo(b.due ?? DateTime(2200));
      });
    final projects = store.of(ItemKind.project);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          DateFormat.yMMMMEEEEd(Localizations.localeOf(context).toString())
              .format(DateTime.now()),
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(height: 10),
        PageHeading(
          store.name.isEmpty
              ? 'Faites de la place à vos ambitions.'
              : 'Bonjour, {name}.'.tr(context, {'name': store.name}),
          'Une vue claire pour choisir la prochaine action. À votre rythme.',
          action: const AddItemButton(ItemKind.task),
        ),
        LayoutBuilder(
          builder: (context, c) {
            final width = c.maxWidth >= 800
                ? (c.maxWidth - 36) / 3
                : c.maxWidth;
            return Wrap(
              spacing: 18,
              runSpacing: 14,
              children: [
                _Metric(
                  'Tâches ouvertes',
                  '${active.length}',
                  Icons.check_circle_outline,
                  width,
                ),
                _Metric(
                  'Projets actifs',
                  '${projects.where((p) => !p.done).length}',
                  Icons.folder_outlined,
                  width,
                ),
                _Metric(
                  'Minutes de concentration',
                  '${focus.focusSeconds ~/ 60}',
                  Icons.timelapse_rounded,
                  width,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, c) {
            final primary = Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Vos prochaines actions'.tr(context),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/tasks'),
                        child: Text('Tout voir'.tr(context)),
                      ),
                    ],
                  ),
                  if (active.isEmpty)
                    EmptyState(
                      title: 'Qu’allez-vous faire avancer ?',
                      message: 'Créez une tâche, avec ou sans projet. Une prochaine action suffit.',
                      onAdd: () => editItem(context, store, ItemKind.task),
                      label: 'Créer une tâche',
                    ),
                  ...active.take(6).map(TaskTile.new),
                ],
              ),
            );
            final secondary = Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.timelapse_rounded, size: 26),
                  const SizedBox(height: 16),
                  Text(
                    'Un temps pour avancer'.tr(context),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    '${(focus.remaining ~/ 60).toString().padLeft(2, '0')}:${(focus.remaining % 60).toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Une seule chose à la fois. Les pauses comptent aussi.'.tr(
                      context,
                    ),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/focus'),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text('Ouvrir le Pomodoro'.tr(context)),
                  ),
                ],
              ),
            );
            return c.maxWidth >= 850
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: primary),
                      const SizedBox(width: 22),
                      Expanded(flex: 4, child: secondary),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [primary, const SizedBox(height: 18), secondary],
                  );
          },
        ),
        const SizedBox(height: 26),
        Text(
          'Les projets qui vous portent'.tr(context),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 18),
        if (projects.isEmpty)
          Panel(
            child: EmptyState(
              title: 'Votre prochain projet commence ici',
              message:
                  'Rassemblez les actions qui contribuent à une même ambition.',
              onAdd: () => editItem(context, store, ItemKind.project),
              label: 'Créer un projet',
            ),
          )
        else
          CollectionCards(projects.take(3).toList()),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.icon, this.width);
  final String label, value;
  final IconData icon;
  final double width;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Panel(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  label.tr(context),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(icon, size: 26, color: Theme.of(context).colorScheme.primary),
        ],
      ),
    ),
  );
}
