import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../../workspace/views/item_editor.dart';

class RelationsScreen extends ConsumerWidget {
  const RelationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref
        .watch(workspaceControllerProvider)
        .items
        .where((i) => i.status != 'archived')
        .toList();
    final columns = [
      items.where((i) => i.kind == ItemKind.goal).toList(),
      items.where((i) => i.kind == ItemKind.project).toList(),
      items
          .where((i) => ![ItemKind.goal, ItemKind.project].contains(i.kind))
          .toList(),
    ];
    final positions = <String, Offset>{};
    for (var c = 0; c < 3; c++) {
      for (var r = 0; r < columns[c].length; r++) {
        positions[columns[c][r].id] = Offset(20 + c * 340.0, 60 + r * 95.0);
      }
    }
    final height = math
        .max(400, columns.map((c) => c.length).reduce(math.max) * 95 + 100)
        .toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          'Voyez ce qui relie vos ambitions.',
          'Un graphe de vos relations réelles. Cliquez sur un élément pour le consulter ou le modifier.',
        ),
        if (positions.isEmpty)
          const Panel(
            child: EmptyState(
              title: 'Les liens apparaîtront ici',
              message: 'Créez un objectif, un projet et des tâches liées depuis leurs formulaires.',
            ),
          )
        else
          Panel(
            padding: const EdgeInsets.all(8),
            child: SizedBox(
              height: 580,
              child: InteractiveViewer(
                constrained: false,
                minScale: .3,
                maxScale: 1.5,
                boundaryMargin: const EdgeInsets.all(100),
                child: SizedBox(
                  width: 1020,
                  height: height,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: RelationshipPainter(
                            positions,
                            items,
                            Theme.of(context).colorScheme.primary
                                .withValues(alpha: .5),
                          ),
                        ),
                      ),
                      for (var c = 0; c < 3; c++)
                        Positioned(
                          left: 20 + c * 340.0,
                          top: 15,
                          child: Text(
                            [
                              'Objectifs',
                              'Projets',
                              'Actions & connaissances',
                            ][c],
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      for (final item in items)
                        Positioned(
                          left: positions[item.id]!.dx,
                          top: positions[item.id]!.dy,
                          width: 265,
                          height: 70,
                          child: Material(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainer,
                            borderRadius: BorderRadius.circular(10),
                            child: InkWell(
                              onTap: () => editItem(
                                context,
                                ref.read(workspaceControllerProvider.notifier),
                                item.kind,
                                item: item,
                              ),
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: const EdgeInsets.all(13),
                                child: Row(
                                  children: [
                                    Icon(
                                      kindIcon(item.kind),
                                      size: 18,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 12),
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
                ),
              ),
            ),
          ),
        const SizedBox(height: 14),
        const Text(
          'Déplacez la vue et zoomez. Une ligne représente un lien explicite vers un projet ou un objectif ; aucune relation n’est inventée.',
        ),
      ],
    );
  }
}

class RelationshipPainter extends CustomPainter {
  RelationshipPainter(this.positions, this.items, this.color);
  final Map<String, Offset> positions;
  final List<WorkspaceItem> items;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    for (final item in items) {
      final to = positions[item.id];
      if (to == null) {
        continue;
      }
      for (final link in [item.projectId, item.goalId]) {
        final from = positions[link];
        if (from == null) {
          continue;
        }
        final a = from + const Offset(265, 35), b = to + const Offset(0, 35);
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..cubicTo(a.dx + 40, a.dy, b.dx - 40, b.dy, b.dx, b.dy),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant RelationshipPainter oldDelegate) =>
      oldDelegate.positions != positions ||
      oldDelegate.items != items ||
      oldDelegate.color != color;
}
