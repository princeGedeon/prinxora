import 'package:material_ui/material_ui.dart';

import '../models/workspace_item.dart';
import '../controllers/workspace_controller.dart';
import '../../../core/widgets/components.dart';
import '../../../core/l10n/app_strings.dart';

Future<void> editItem(
  BuildContext context,
  WorkspaceController store,
  ItemKind kind, {
  WorkspaceItem? item,
  String? projectId,
  DateTime? start,
}) => showDialog<void>(
  context: context,
  builder: (_) => ItemEditor(
    store: store,
    kind: kind,
    item: item,
    projectId: projectId,
    initialStart: start,
  ),
);

class ItemEditor extends StatefulWidget {
  const ItemEditor({
    super.key,
    required this.store,
    required this.kind,
    this.item,
    this.projectId,
    this.initialStart,
  });
  final WorkspaceController store;
  final ItemKind kind;
  final WorkspaceItem? item;
  final String? projectId;
  final DateTime? initialStart;
  @override
  State<ItemEditor> createState() => _ItemEditorState();
}

class _ItemEditorState extends State<ItemEditor> {
  final form = GlobalKey<FormState>();
  late final TextEditingController title, body, minutes;
  late String status;
  late int priority;
  String? projectId, goalId;
  DateTime? start, due;
  String? error;
  @override
  void initState() {
    super.initState();
    final item = widget.item;
    title = TextEditingController(text: item?.title);
    body = TextEditingController(text: item?.body);
    minutes = TextEditingController(text: '${item?.minutes ?? 25}');
    status = item?.status ?? 'todo';
    priority = item?.priority ?? 1;
    projectId = item?.projectId ?? widget.projectId;
    goalId = item?.goalId;
    start = item?.start ?? widget.initialStart;
    if (widget.kind == ItemKind.event && start == null) {
      final now = DateTime.now();
      start = DateTime(now.year, now.month, now.day, now.hour + 1);
    }
    due = item?.due;
  }

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    minutes.dispose();
    super.dispose();
  }

  Future<void> pickDate(bool isStart) async {
    final current = (isStart ? start : due) ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (!mounted || time == null) {
      return;
    }
    setState(() {
      final value = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      if (isStart) {
        start = value;
      } else {
        due = value;
      }
    });
  }

  void submit() {
    if (!form.currentState!.validate()) {
      return;
    }
    if (start != null && due != null && due!.isBefore(start!)) {
      setState(() => error = 'La fin doit être après le début.'.tr(context));
      return;
    }
    try {
      widget.store.save(
        WorkspaceItem(
          id: widget.item?.id,
          kind: widget.kind,
          title: title.text.trim(),
          body: body.text,
          status: status,
          priority: priority,
          projectId: projectId,
          goalId: goalId,
          start: start,
          due: due,
          minutes: int.parse(minutes.text),
          created: widget.item?.created,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() => error = 'Enregistrement impossible : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final projects = widget.store
        .of(ItemKind.project)
        .where((p) => p.id != widget.item?.id)
        .toList();
    final goals = widget.store
        .of(ItemKind.goal)
        .where((p) => p.id != widget.item?.id)
        .toList();
    // Keep archived links editable without silently dropping their relations.
    for (final linked in [
      widget.store.find(projectId),
      widget.store.find(goalId),
    ]) {
      if (linked?.kind == ItemKind.project &&
          !projects.any((p) => p.id == linked!.id)) {
        projects.add(linked!);
      }
      if (linked?.kind == ItemKind.goal &&
          !goals.any((p) => p.id == linked!.id)) {
        goals.add(linked!);
      }
    }
    return AlertDialog(
      title: Text(
        '${(widget.item == null ? 'Créer' : 'Modifier').tr(context)} · ${widget.kind.label.tr(context)}',
      ),
      content: SizedBox(
        width: 580,
        child: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: title,
                  autofocus: true,
                  maxLength: 500,
                  decoration: InputDecoration(labelText: 'Titre'.tr(context)),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Ajoutez un titre.'.tr(context)
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: body,
                  minLines: widget.kind == ItemKind.note ? 8 : 3,
                  maxLines: 16,
                  decoration: InputDecoration(
                    labelText: widget.kind == ItemKind.note
                        ? 'Contenu (texte / Markdown)'.tr(context)
                        : 'Description et notes'.tr(context),
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: InputDecoration(
                          labelText: 'Statut'.tr(context),
                        ),
                        items: ['todo', 'doing', 'done', 'archived']
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(statusLabel(s).tr(context)),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => status = v!),
                      ),
                    ),
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<int>(
                        initialValue: priority,
                        decoration: InputDecoration(
                          labelText: 'Priorité'.tr(context),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 0,
                            child: Text('Basse'.tr(context)),
                          ),
                          DropdownMenuItem(
                            value: 1,
                            child: Text('Normale'.tr(context)),
                          ),
                          DropdownMenuItem(
                            value: 2,
                            child: Text('Haute'.tr(context)),
                          ),
                        ],
                        onChanged: (v) => setState(() => priority = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (widget.kind != ItemKind.goal &&
                    widget.kind != ItemKind.project) ...[
                  DropdownButtonFormField<String>(
                    initialValue: projectId ?? '',
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Projet lié (facultatif)'.tr(context),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text('Aucun projet'.tr(context)),
                      ),
                      ...projects.map(
                        (p) => DropdownMenuItem(
                          value: p.id,
                          child: Text(p.title, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => projectId = v == '' ? null : v),
                  ),
                  const SizedBox(height: 16),
                ],
                if (widget.kind != ItemKind.goal) ...[
                  DropdownButtonFormField<String>(
                    initialValue: goalId ?? '',
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Objectif lié (facultatif)'.tr(context),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text('Aucun objectif'.tr(context)),
                      ),
                      ...goals.map(
                        (p) => DropdownMenuItem(
                          value: p.id,
                          child: Text(p.title, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => goalId = v == '' ? null : v),
                  ),
                  const SizedBox(height: 16),
                ],
                if (widget.kind != ItemKind.note) ...[
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => pickDate(true),
                        icon: const Icon(Icons.event, size: 18),
                        label: Text(
                          start == null
                              ? 'Début facultatif'.tr(context)
                              : '${dateLabel(start)} ${timeLabel(start!)}',
                        ),
                      ),
                      if (start != null && widget.kind != ItemKind.event)
                        IconButton(
                          tooltip: 'Retirer le début',
                          onPressed: () => setState(() => start = null),
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => pickDate(false),
                        icon: const Icon(Icons.event_available, size: 18),
                        label: Text(
                          due == null
                              ? 'Fin / échéance'.tr(context)
                              : '${dateLabel(due)} ${timeLabel(due!)}',
                        ),
                      ),
                      if (due != null)
                        IconButton(
                          tooltip: 'Retirer la fin',
                          onPressed: () => setState(() => due = null),
                          icon: const Icon(Icons.close, size: 18),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: minutes,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Durée estimée (minutes)'.tr(context),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      return n == null || n < 1 || n > 1440
                          ? 'Durée entre 1 et 1 440 minutes.'.tr(context)
                          : null;
                    },
                  ),
                ],
                if (widget.item != null &&
                    (widget.kind == ItemKind.project ||
                        widget.kind == ItemKind.goal)) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Éléments liés'.tr(context),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  ...widget.store.items
                      .where(
                        (i) =>
                            i.projectId == widget.item!.id ||
                            i.goalId == widget.item!.id,
                      )
                      .map(
                        (i) => ListTile(
                          dense: true,
                          leading: Icon(kindIcon(i.kind), size: 18),
                          title: Text(i.title),
                          subtitle: Text(statusLabel(i.status)),
                          onTap: () =>
                              editItem(context, widget.store, i.kind, item: i),
                        ),
                      ),
                ],
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        if (widget.item != null && status != 'archived')
          TextButton(
            onPressed: () async {
              final yes = await confirm(
                context,
                'Archiver cet élément ?',
                'Il sera masqué des vues actives mais conservé dans les archives.',
              );
              if (!yes || !mounted) {
                return;
              }
              setState(() => status = 'archived');
              submit();
            },
            child: Text('Archiver'.tr(context)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Annuler'.tr(context)),
        ),
        FilledButton(onPressed: submit, child: Text('Enregistrer'.tr(context))),
      ],
    );
  }
}
