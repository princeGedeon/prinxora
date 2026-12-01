import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../../workspace/views/item_editor.dart';
import '../../workspace/views/workspace_widgets.dart';

class CollectionsScreen extends ConsumerWidget {
  const CollectionsScreen(this.kind, {super.key});
  final ItemKind kind;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(workspaceControllerProvider);
    final store = ref.read(workspaceControllerProvider.notifier);
    final values = store.of(kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeading(
          kind == ItemKind.goal
              ? 'Gardez le cap.'
              : 'De l’intention à l’action.',
          kind == ItemKind.goal
              ? 'Vos ambitions donnent une direction. Vos tâches rendent leur progression visible.'
              : 'Un même espace pour vos projets de recherche, de travail et de vie.',
          action: AddItemButton(kind),
        ),
        if (values.isEmpty)
          Panel(
            child: EmptyState(
              title: 'Aucun ${kind.label.toLowerCase()} pour le moment',
              message: 'Commencez simplement. Vous pourrez préciser les détails plus tard.',
              onAdd: () => editItem(context, store, kind),
              label: 'Créer un ${kind.label.toLowerCase()}',
            ),
          )
        else
          CollectionCards(values),
      ],
    );
  }
}
