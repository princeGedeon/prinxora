import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/components.dart';
import '../core/l10n/app_strings.dart';
import '../core/widgets/brand_mark.dart';
import '../features/search/views/search_dialog.dart';
import '../features/workspace/controllers/workspace_controller.dart';
import '../features/workspace/models/workspace_item.dart';
import '../features/workspace/views/item_editor.dart';
import '../features/workspace/views/workspace_widgets.dart';
import '../features/profiles/views/profiles_dialog.dart';

const navigation = <(String, String, IconData)>[
  ('/', 'Vue d’ensemble', Icons.space_dashboard_outlined),
  ('/assistant', 'Assistant', Icons.chat_bubble_outline_rounded),
  ('/goals', 'Objectifs', Icons.flag_outlined),
  ('/projects', 'Projets', Icons.folder_outlined),
  ('/tasks', 'Tâches', Icons.check_circle_outline),
  ('/planning', 'Planning', Icons.calendar_month_outlined),
  ('/routines', 'Routines', Icons.repeat_rounded),
  ('/focus', 'Concentration', Icons.timelapse_rounded),
  ('/notes', 'Notes & connaissances', Icons.auto_stories_outlined),
  ('/relations', 'Liens entre éléments', Icons.hub_outlined),
  ('/reviews', 'Bilans', Icons.insights_outlined),
  ('/settings', 'Paramètres', Icons.tune_rounded),
];

class WorkspaceShell extends ConsumerWidget {
  const WorkspaceShell({super.key, required this.child, required this.path});
  final Widget child;
  final String path;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(workspaceControllerProvider.notifier);
    final entry = navigation.firstWhere(
      (e) => e.$1 == path,
      orElse: () => navigation.first,
    );
    void search() => showDialog<void>(
      context: context,
      builder: (dialogContext) => SearchDialog(
        onOpen: (item) {
          Navigator.pop(dialogContext);
          editItem(context, controller, item.kind, item: item);
        },
      ),
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): search,
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
            editItem(context, controller, ItemKind.task),
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final desktop = constraints.maxWidth >= 1050;
          return Scaffold(
            drawer: desktop ? null : Drawer(child: _Sidebar(path)),
            body: SafeArea(
              child: Row(
                children: [
                  if (desktop) SizedBox(width: 248, child: _Sidebar(path)),
                  Expanded(
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: desktop ? 34 : 12,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              if (!desktop)
                                Builder(
                                  builder: (context) => IconButton(
                                    tooltip: 'Navigation'.tr(context),
                                    onPressed: () =>
                                        Scaffold.of(context).openDrawer(),
                                    icon: const Icon(Icons.menu),
                                  ),
                                ),
                              Expanded(
                                child: Text(
                                  entry.$2.tr(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Rechercher (Ctrl+K)'.tr(context),
                                onPressed: search,
                                icon: const Icon(Icons.search_rounded),
                              ),
                              IconButton(
                                tooltip: 'Changer le thème'.tr(context),
                                onPressed: () => perform(
                                  context,
                                  () => controller.preference(
                                    'theme',
                                    Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? 'light'
                                        : 'dark',
                                  ),
                                ),
                                icon: Icon(
                                  Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Icons.light_mode_outlined
                                      : Icons.dark_mode_outlined,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const ProfilesButton(),
                            ],
                          ),
                        ),
                        Divider(
                          height: 1,
                          color: Theme.of(context).dividerColor
                              .withValues(alpha: .12),
                        ),
                        Expanded(child: child),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar(this.path);
  final String path;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 28, 20, 32),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const BrandMark(),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Prinxora',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.8,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: [
              for (var i = 0; i < navigation.length; i++) ...[
                if (i == 1 || i == 7 || i == 10) const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: ListTile(
                    selected: path == navigation[i].$1,
                    selectedTileColor: Theme.of(context).colorScheme.primary
                        .withValues(alpha: .12),
                    selectedColor: Theme.of(context).colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    leading: Icon(navigation[i].$3, size: 20),
                    title: Text(
                      navigation[i].$2.tr(context),
                      style: const TextStyle(fontSize: 13),
                    ),
                    dense: true,
                    onTap: () {
                      if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
                        Navigator.pop(context);
                      }
                      context.go(navigation[i].$1);
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.circle, size: 7, color: mint),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Vos données, ici.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 7),
              Text(
                'SQLite local · version 0.2.1',
                style: TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
