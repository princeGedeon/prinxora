import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database/local_database.dart';
import '../features/workspace/repositories/workspace_repository.dart';
import '../services/backups/backup_service.dart';
import '../features/profiles/models/local_profile.dart';

/// Overridden at bootstrap, never opened from a widget or controller.
final databaseProvider = Provider<LocalDatabase>(
  (ref) => throw StateError('Base non initialisée'),
  dependencies: [],
);
final databasePathProvider = Provider<String>(
  (ref) => ':memory:',
  dependencies: [],
);
final profileIdentityProvider = Provider<LocalProfile?>(
  (ref) => null,
  dependencies: [],
);
final profilesEnabledProvider = Provider<bool>((ref) => false);
final workspaceRepositoryProvider = Provider<WorkspaceRepository>(
  (ref) => WorkspaceRepository(ref.watch(databaseProvider)),
  dependencies: [databaseProvider],
);
final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    ref.watch(databaseProvider),
    ref.watch(databasePathProvider),
    profile: ref.watch(profileIdentityProvider),
  ),
  dependencies: [
    databaseProvider,
    databasePathProvider,
    profileIdentityProvider,
  ],
);
