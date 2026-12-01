import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/providers.dart';
import '../features/profiles/controllers/profiles_controller.dart';
import '../features/profiles/repositories/profiles_repository.dart';
import 'app.dart';

final _sessionProvider = Provider<ProfileSession>(
  (ref) => throw StateError('Session non initialisée'),
  dependencies: [],
);

/// A fresh scoped provider graph and route tree for each profile.
/// Disposing the scope disposes timers/controllers before the SQLite connection.
class ProfileHost extends ConsumerWidget {
  const ProfileHost({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(profilesControllerProvider.select((s) => s.activeId));
    return _ProfileScope(
      key: ValueKey(id),
      id: id,
      repository: ref.read(profilesRepositoryProvider),
    );
  }
}

class _ProfileScope extends StatefulWidget {
  const _ProfileScope({super.key, required this.id, required this.repository});
  final String id;
  final ProfilesRepository repository;
  @override
  State<_ProfileScope> createState() => _ProfileScopeState();
}

class _ProfileScopeState extends State<_ProfileScope> {
  late final Widget scope;
  @override
  void initState() {
    super.initState();
    // Keep override identities stable when profile metadata changes.
    scope = ProviderScope(
      overrides: [
        _sessionProvider.overrideWith((ref) {
          final session = widget.repository.openSession(widget.id);
          ref.onDispose(session.close);
          return session;
        }),
        databaseProvider.overrideWith(
          (ref) => ref.watch(_sessionProvider).database,
        ),
        databasePathProvider.overrideWith(
          (ref) => ref.watch(_sessionProvider).path,
        ),
        profileIdentityProvider.overrideWith(
          (ref) => ref
              .watch(profilesControllerProvider)
              .profiles
              .firstWhere((p) => p.id == widget.id),
        ),
      ],
      child: const PrinxoraApp(),
    );
  }

  @override
  Widget build(BuildContext context) => scope;
}
