import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import '../../../core/l10n/app_strings.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';

class SearchDialog extends ConsumerStatefulWidget {
  const SearchDialog({super.key, required this.onOpen});
  final ValueChanged<WorkspaceItem> onOpen;
  @override
  ConsumerState<SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends ConsumerState<SearchDialog> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final results = ref
        .watch(workspaceControllerProvider)
        .items
        .where(
          (i) =>
              i.status != 'archived' &&
              '${i.title} ${i.body}'.toLowerCase().contains(
                query.toLowerCase(),
              ),
        )
        .take(40)
        .toList();
    return AlertDialog(
      title: Text('Retrouver une idée, un projet, une action'.tr(context)),
      content: SizedBox(
        width: 650,
        height: 430,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Rechercher dans les titres et les textes'.tr(
                  context,
                ),
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => query = v),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: results.isEmpty
                  ? Center(child: Text('Aucun résultat.'.tr(context)))
                  : ListView(
                      children: results
                          .map(
                            (i) => ListTile(
                              leading: Icon(kindIcon(i.kind)),
                              title: Text(i.title),
                              subtitle: Text(i.kind.label.tr(context)),
                              onTap: () => widget.onOpen(i),
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Fermer'.tr(context)),
        ),
      ],
    );
  }
}
