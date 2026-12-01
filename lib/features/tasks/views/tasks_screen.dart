import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import '../../../core/l10n/app_strings.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../../workspace/views/item_editor.dart';
import '../../workspace/views/workspace_widgets.dart';
import 'timeline_view.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key, this.projectId});
  final String? projectId;
  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  String view = 'list', filter = 'active', query = '';
  @override
  Widget build(BuildContext context) {
    ref.watch(workspaceControllerProvider);
    final store = ref.read(workspaceControllerProvider.notifier);
    final values = store.items
        .where(
          (i) =>
              i.kind == ItemKind.task &&
              (filter == 'archived'
                  ? i.status == 'archived'
                  : filter == 'done'
                  ? i.done
                  : i.status != 'archived' && (view == 'kanban' || !i.done)) &&
              (widget.projectId == null || i.projectId == widget.projectId) &&
              '${i.title} ${i.body}'.toLowerCase().contains(
                query.toLowerCase(),
              ),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          'Une prochaine action suffit.',
          'Liste, Kanban ou chronologie : les mêmes tâches, toujours reliées.',
          action: AddItemButton(ItemKind.task),
        ),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: 'list',
                    label: Text('Liste'.tr(context)),
                  ),
                  ButtonSegment(value: 'kanban', label: Text('Kanban')),
                  ButtonSegment(
                    value: 'gantt',
                    label: Text('Chronologie'.tr(context)),
                  ),
                ],
                selected: {view},
                onSelectionChanged: (v) => setState(() => view = v.first),
              ),
            ),
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<String>(
                initialValue: filter,
                isExpanded: true,
                decoration: InputDecoration(labelText: 'Afficher'.tr(context)),
                items: [
                  DropdownMenuItem(
                    value: 'active',
                    child: Text('À faire et en cours'.tr(context)),
                  ),
                  DropdownMenuItem(
                    value: 'done',
                    child: Text('Terminées'.tr(context)),
                  ),
                  DropdownMenuItem(
                    value: 'archived',
                    child: Text('Archives'.tr(context)),
                  ),
                ],
                onChanged: (v) => setState(() => filter = v!),
              ),
            ),
            SizedBox(
              width: 240,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Filtrer les tâches'.tr(context),
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => query = v),
              ),
            ),
          ],
        ),
        if (widget.projectId != null)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              'Projet : ${store.find(widget.projectId)?.title ?? 'Projet introuvable'}',
            ),
          ),
        const SizedBox(height: 24),
        if (view == 'kanban')
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final status
                    in filter == 'archived'
                        ? ['archived']
                        : ['todo', 'doing', 'done'])
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: DragTarget<WorkspaceItem>(
                      onAcceptWithDetails: (details) => perform(
                        context,
                        () => store.save(details.data.withStatus(status)),
                      ),
                      builder: (context, candidates, rejected) => SizedBox(
                        width: 290,
                        child: Panel(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                '${statusLabel(status).tr(context)} (${values.where((v) => v.status == status).length})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 18),
                              ...values
                                  .where((v) => v.status == status)
                                  .map(
                                    (item) => LongPressDraggable<WorkspaceItem>(
                                      data: item,
                                      feedback: Material(
                                        child: SizedBox(
                                          width: 260,
                                          child: Padding(
                                            padding: const EdgeInsets.all(20),
                                            child: Text(item.title),
                                          ),
                                        ),
                                      ),
                                      child: Card(
                                        elevation: 0,
                                        child: Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              InkWell(
                                                onTap: () => editItem(
                                                  context,
                                                  store,
                                                  item.kind,
                                                  item: item,
                                                ),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 10,
                                                      ),
                                                  child: Text(item.title),
                                                ),
                                              ),
                                              Text(
                                                '${dateLabel(item.due)} · ${item.minutes} min',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                ),
                                              ),
                                              DropdownButton<String>(
                                                value: item.status,
                                                isExpanded: true,
                                                items:
                                                    [
                                                          'todo',
                                                          'doing',
                                                          'done',
                                                          'archived',
                                                        ]
                                                        .map(
                                                          (
                                                            s,
                                                          ) => DropdownMenuItem(
                                                            value: s,
                                                            child: Text(
                                                              statusLabel(s)
                                                                  .tr(context),
                                                              style:
                                                                  const TextStyle(
                                                                    fontSize:
                                                                        12,
                                                                  ),
                                                            ),
                                                          ),
                                                        )
                                                        .toList(),
                                                onChanged: (v) => perform(
                                                  context,
                                                  () => store.save(
                                                    item.withStatus(v!),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              if (values.every((v) => v.status != status))
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 50),
                                  child: Text(
                                    'Déposez une tâche ici.'.tr(context),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          )
        else if (view == 'gantt')
          TimelineView(values)
        else
          Panel(
            child: values.isEmpty
                ? const EmptyState(
                    title: 'Aucune tâche dans cette vue',
                    message: 'Créez une tâche ou modifiez vos filtres.',
                  )
                : Column(children: values.map(TaskTile.new).toList()),
          ),
      ],
    );
  }
}
