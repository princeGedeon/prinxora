import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import '../../../core/l10n/app_strings.dart';
import '../controllers/workspace_controller.dart';
import '../models/workspace_item.dart';
import 'item_editor.dart';

void perform(BuildContext context, VoidCallback action) {
  try {
    action();
  } catch (e) {
    showMessage(context, 'Action non enregistrée : $e');
  }
}

class AddItemButton extends ConsumerWidget {
  const AddItemButton(this.kind, {super.key});
  final ItemKind kind;
  @override
  Widget build(BuildContext context, WidgetRef ref) => FilledButton.icon(
    onPressed: () =>
        editItem(context, ref.read(workspaceControllerProvider.notifier), kind),
    icon: const Icon(Icons.add, size: 19),
    label: Text(
      'Créer · {kind}'.tr(context, {
        'kind': kind.label.tr(context).toLowerCase(),
      }),
    ),
  );
}

class TaskTile extends ConsumerWidget {
  const TaskTile(this.task, {super.key});
  final WorkspaceItem task;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);
    return ItemTile(
      item: task,
      contextLabel: controller.find(task.projectId)?.title,
      onOpen: () => editItem(context, controller, task.kind, item: task),
      onToggle: () => perform(
        context,
        () => controller.save(task.withStatus(task.done ? 'todo' : 'done')),
      ),
    );
  }
}

class CollectionCards extends ConsumerWidget {
  const CollectionCards(this.items, {super.key});
  final List<WorkspaceItem> items;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);
    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth >= 1100
            ? 3
            : c.maxWidth >= 620
            ? 2
            : 1;
        final width = (c.maxWidth - (columns - 1) * 18) / columns;
        return Wrap(
          spacing: 18,
          runSpacing: 18,
          children: items.map((item) {
            final progress = controller.progress(item);
            return SizedBox(
              width: width,
              child: Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          kindIcon(item.kind),
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Modifier et voir les liens',
                          onPressed: () => editItem(
                            context,
                            controller,
                            item.kind,
                            item: item,
                          ),
                          icon: const Icon(Icons.more_horiz),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.body.isEmpty
                          ? 'Ajoutez des tâches pour avancer.'.tr(context)
                          : item.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 24),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 16,
                      children: [
                        Text('${(progress * 100).round()} %'),
                        Text(dateLabel(item.due)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Calcul : tâches liées terminées / tâches liées.'.tr(
                        context,
                      ),
                      style: const TextStyle(fontSize: 11),
                    ),
                    if (item.kind == ItemKind.project)
                      TextButton.icon(
                        onPressed: () =>
                            context.go('/tasks?project=${item.id}'),
                        icon: const Icon(Icons.arrow_forward, size: 15),
                        label: Text('Voir les tâches'.tr(context)),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
