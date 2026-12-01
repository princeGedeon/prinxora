import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../../workspace/views/item_editor.dart';
import '../../workspace/views/workspace_widgets.dart';

class RoutinesScreen extends ConsumerWidget {
  const RoutinesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);
    final routines = controller.of(ItemKind.routine);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          'La régularité, sans pression.',
          'Routines quotidiennes : cochez aujourd’hui, reprenez demain. Aucun retard accumulé.',
          action: AddItemButton(ItemKind.routine),
        ),
        Panel(
          child: routines.isEmpty
              ? const EmptyState(
                  title: 'Un petit rendez-vous avec vous-même',
                  message: 'Lecture, anglais, sport… Ajoutez une routine quotidienne sans série imposée.',
                )
              : Column(
                  children: routines
                      .map(
                        (r) => ListTile(
                          leading: Checkbox(
                            value: controller.checked(r),
                            onChanged: (_) => perform(
                              context,
                              () => controller.toggleRoutine(r),
                            ),
                          ),
                          title: Text(r.title),
                          subtitle: Text(
                            '${r.minutes} min · ${controller.checked(r) ? 'Fait aujourd’hui' : 'À votre rythme'}',
                          ),
                          trailing: IconButton(
                            tooltip: 'Modifier',
                            onPressed: () =>
                                editItem(context, controller, r.kind, item: r),
                            icon: const Icon(Icons.more_horiz),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Fréquences hebdomadaires et personnalisées, et notifications système : à venir.',
        ),
      ],
    );
  }
}
