import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/widgets/components.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../controllers/assistant_controller.dart';

class AssistantContextDialog extends ConsumerStatefulWidget {
  const AssistantContextDialog({super.key});
  @override
  ConsumerState<AssistantContextDialog> createState() =>
      _AssistantContextDialogState();
}

class _AssistantContextDialogState
    extends ConsumerState<AssistantContextDialog> {
  late final Set<String> selected;
  @override
  void initState() {
    super.initState();
    selected = {...ref.read(assistantControllerProvider).selectedIds};
  }

  @override
  Widget build(BuildContext context) {
    final items = ref
        .watch(workspaceControllerProvider)
        .items
        .where((i) => i.status != 'archived')
        .toList();
    return AlertDialog(
      title: Text('Choisir le contexte partagé'.tr(context)),
      content: SizedBox(
        width: 650,
        height: 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Les titres, descriptions et dates des éléments cochés seront envoyés avec votre prochain message. Maximum 30 éléments. Rien n’est envoyé en fermant cette fenêtre.'
                  .tr(context),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: items.isEmpty
                  ? Center(child: Text('Aucun élément disponible.'.tr(context)))
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return CheckboxListTile(
                          value: selected.contains(item.id),
                          title: Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${item.kind.label.tr(context)} · ${dateLabel(item.due)}',
                          ),
                          onChanged: (value) => setState(() {
                            if (value == true) {
                              if (selected.length >= 30) {
                                return;
                              }
                              selected.add(item.id);
                            } else {
                              selected.remove(item.id);
                            }
                          }),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => setState(selected.clear),
          child: Text('Tout désélectionner'.tr(context)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Annuler'.tr(context)),
        ),
        FilledButton(
          onPressed: () {
            ref
                .read(assistantControllerProvider.notifier)
                .selectContext(selected);
            Navigator.pop(context);
          },
          child: Text('Appliquer'.tr(context)),
        ),
      ],
    );
  }
}
