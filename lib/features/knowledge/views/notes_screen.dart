import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_action.dart';
import '../../../core/widgets/components.dart';
import '../../settings/controllers/data_transfer_controller.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../../workspace/views/item_editor.dart';
import '../../workspace/views/workspace_widgets.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);
    final notes = controller.of(ItemKind.note);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          'Gardez une trace de vos idées.',
          'Notes en texte / Markdown, reliées à vos projets et objectifs.',
          action: AddItemButton(ItemKind.note),
        ),
        Panel(
          child: notes.isEmpty
              ? const EmptyState(
                  title: 'Une idée mérite un endroit où rester',
                  message: 'Ajoutez une note, un compte rendu ou une référence sous forme de texte.',
                )
              : Column(
                  children: notes
                      .map(
                        (n) => ListTile(
                          leading: const Icon(Icons.description_outlined),
                          title: Text(n.title),
                          subtitle: Text(
                            n.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () =>
                              editItem(context, controller, n.kind, item: n),
                          trailing: IconButton(
                            tooltip: 'Exporter en Markdown',
                            onPressed: () => runAction(context, () async {
                              final path = await ref
                                  .read(dataTransferControllerProvider)
                                  .export('md', note: n);
                              return path?.message;
                            }),
                            icon: const Icon(Icons.file_download_outlined),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}
