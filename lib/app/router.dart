import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/dashboard/views/dashboard_screen.dart';
import '../features/assistant/views/assistant_screen.dart';
import '../features/knowledge/views/notes_screen.dart';
import '../features/onboarding/views/onboarding_screen.dart';
import '../features/planning/views/planning_screen.dart';
import '../features/pomodoro/views/focus_screen.dart';
import '../features/projects/views/collections_screen.dart';
import '../features/relations/views/relations_screen.dart';
import '../features/reviews/views/review_screen.dart';
import '../features/routines/views/routines_screen.dart';
import '../features/settings/views/settings_screen.dart';
import '../features/tasks/views/tasks_screen.dart';
import '../features/workspace/controllers/workspace_controller.dart';
import '../features/workspace/models/workspace_item.dart';
import 'workspace_shell.dart';
import 'page_viewport.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(
    workspaceControllerProvider.select((s) => s.preferences['onboarded']),
    (_, value) => refresh.value++,
  );
  final router = GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final onboarded = ref
          .read(workspaceControllerProvider.notifier)
          .onboarded;
      return !onboarded && state.uri.path != '/onboarding'
          ? '/onboarding'
          : null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => Onboarding(
          store: ref.read(workspaceControllerProvider.notifier),
          reconfigure: ref.read(workspaceControllerProvider.notifier).onboarded,
          onFinished: () => GoRouter.of(context).go('/'),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            WorkspaceShell(path: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/assistant',
            builder: (_, state) => const PageViewport(child: AssistantScreen()),
          ),
          GoRoute(
            path: '/',
            builder: (_, state) => const PageViewport(child: DashboardScreen()),
          ),
          GoRoute(
            path: '/goals',
            builder: (_, state) =>
                const PageViewport(child: CollectionsScreen(ItemKind.goal)),
          ),
          GoRoute(
            path: '/projects',
            builder: (_, state) =>
                const PageViewport(child: CollectionsScreen(ItemKind.project)),
          ),
          GoRoute(
            path: '/tasks',
            builder: (_, state) => PageViewport(
              child: TasksScreen(
                key: ValueKey(state.uri.toString()),
                projectId: state.uri.queryParameters['project'],
              ),
            ),
          ),
          GoRoute(
            path: '/planning',
            builder: (_, state) => const PageViewport(child: PlanningScreen()),
          ),
          GoRoute(
            path: '/routines',
            builder: (_, state) => const PageViewport(child: RoutinesScreen()),
          ),
          GoRoute(
            path: '/focus',
            builder: (_, state) => const PageViewport(child: FocusScreen()),
          ),
          GoRoute(
            path: '/notes',
            builder: (_, state) => const PageViewport(child: NotesScreen()),
          ),
          GoRoute(
            path: '/relations',
            builder: (_, state) => const PageViewport(child: RelationsScreen()),
          ),
          GoRoute(
            path: '/reviews',
            builder: (_, state) => const PageViewport(child: ReviewScreen()),
          ),
          GoRoute(
            path: '/settings',
            builder: (_, state) => const PageViewport(child: SettingsScreen()),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
}, dependencies: [workspaceControllerProvider]);
