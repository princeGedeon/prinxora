import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import '../../pomodoro/controllers/focus_controller.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../../workspace/views/item_editor.dart';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);
    final focus = ref.watch(focusControllerProvider);
    final tasks = controller.of(ItemKind.task),
        done = controller.of(ItemKind.task).where((t) => t.done).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          'Prenez un peu de recul.',
          'Un état des lieux local, sans score imposé et sans IA.',
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Votre activité actuelle',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              Text(
                '$done tâche(s) terminée(s) sur ${tasks.length} tâche(s) non archivées.',
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: tasks.isEmpty ? 0 : done / tasks.length,
                minHeight: 9,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 24),
              Text(
                '${controller.of(ItemKind.project).length} projets · ${controller.of(ItemKind.goal).length} objectifs · ${controller.of(ItemKind.note).length} notes',
              ),
              const SizedBox(height: 14),
              Text(
                '${focus.completed} sessions de concentration terminées, soit ${focus.focusSeconds ~/ 60} minutes cumulées.',
              ),
              const SizedBox(height: 24),
              const Text(
                'Ce bilan est cumulatif : le suivi historique hebdomadaire détaillé n’est pas encore disponible.',
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => editItem(context, controller, ItemKind.note),
                icon: const Icon(Icons.edit_note),
                label: const Text('Écrire mon bilan'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
