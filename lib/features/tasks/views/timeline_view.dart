import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../../workspace/views/item_editor.dart';

class TimelineView extends ConsumerStatefulWidget {
  const TimelineView(this.items, {super.key});
  final List<WorkspaceItem> items;
  @override
  ConsumerState<TimelineView> createState() => _TimelineViewState();
}

class _TimelineViewState extends ConsumerState<TimelineView> {
  DateTime origin = dayOnly(DateTime.now());
  @override
  Widget build(BuildContext context) {
    final dated = widget.items.where((v) => v.start != null || v.due != null);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chronologie datée · aperçu Gantt',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text(
            'Les dépendances et le déplacement des barres viendront ensuite. Les tâches sans date ne sont pas représentées.',
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                tooltip: '14 jours précédents',
                onPressed: () => setState(
                  () => origin = origin.subtract(const Duration(days: 14)),
                ),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(dateLabel(origin)),
              IconButton(
                tooltip: '14 jours suivants',
                onPressed: () => setState(
                  () => origin = origin.add(const Duration(days: 14)),
                ),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 1080,
              child: Column(
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 240),
                      ...List.generate(
                        14,
                        (i) => SizedBox(
                          width: 60,
                          child: Center(
                            child: Text(
                              DateFormat('dd/MM')
                                  .format(origin.add(Duration(days: i))),
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...dated.map((item) {
                    final left = dayOnly(item.start ?? item.due!)
                        .difference(origin)
                        .inDays;
                    final right = dayOnly(item.due ?? item.start!)
                        .difference(origin)
                        .inDays;
                    return SizedBox(
                      height: 55,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 240,
                            child: TextButton(
                              onPressed: () => editItem(
                                context,
                                ref.read(workspaceControllerProvider.notifier),
                                item.kind,
                                item: item,
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 840,
                            height: 38,
                            child: Stack(
                              children: [
                                for (var i = 0; i < 14; i++)
                                  Positioned(
                                    left: i * 60,
                                    top: 0,
                                    bottom: 0,
                                    child: VerticalDivider(
                                      color: Theme.of(context).dividerColor
                                          .withValues(alpha: .15),
                                    ),
                                  ),
                                if (right >= 0 && left <= 13)
                                  Positioned(
                                    left: math.max(0, left) * 60.0,
                                    top: 7,
                                    height: 24,
                                    width:
                                        (math.min(13, right) -
                                                math.max(0, left) +
                                                1) *
                                            60.0 -
                                        4,
                                    child: Tooltip(
                                      message:
                                          '${dateLabel(item.start)} → ${dateLabel(item.due)}',
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: item.done
                                              ? mint
                                              : Theme.of(context)
                                                    .colorScheme
                                                    .primary,
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  if (dated.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(30),
                      child: Text(
                        'Ajoutez un début ou une échéance à vos tâches.',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
