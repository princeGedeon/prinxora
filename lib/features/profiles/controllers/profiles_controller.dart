import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/local_profile.dart';
import '../repositories/profiles_repository.dart';

final profilesRepositoryProvider = Provider<ProfilesRepository>(
  (ref) => throw StateError('Registre de profils non initialisé'),
  dependencies: [],
);
final profilesControllerProvider =
    NotifierProvider<ProfilesController, ProfileCatalog>(
      ProfilesController.new,
      dependencies: [profilesRepositoryProvider],
    );

/// Shared across profile scopes. Blocks switching during asynchronous data IO.
final sessionActivityProvider = Provider<SessionActivity>(
  (ref) => SessionActivity(),
);

class SessionActivity {
  bool _busy = false;
  bool get busy => _busy;
  Future<T> protect<T>(Future<T> Function() operation) async {
    ensureIdle();
    _busy = true;
    try {
      return await operation();
    } finally {
      _busy = false;
    }
  }

  void ensureIdle() {
    if (_busy) {
      throw StateError(
        'Une opération de fichiers est en cours. Attendez sa fin avant de changer de profil.',
      );
    }
  }
}

class ProfilesController extends Notifier<ProfileCatalog> {
  ProfilesRepository get _repository => ref.read(profilesRepositoryProvider);
  @override
  ProfileCatalog build() => ref.watch(profilesRepositoryProvider).load();
  void switchTo(String id) {
    ref.read(sessionActivityProvider).ensureIdle();
    _repository.activate(id);
    state = _repository.load();
  }

  LocalProfile create(String name, int color, String avatar) {
    ref.read(sessionActivityProvider).ensureIdle();
    final profile = _repository.create(name, color: color, avatar: avatar);
    state = _repository.load();
    return profile;
  }

  void edit(String id, String name, int color, String avatar) {
    _repository.edit(id, name, color, avatar);
    state = _repository.load();
  }

  void archive(String id) {
    ref.read(sessionActivityProvider).ensureIdle();
    _repository.archive(id);
    state = _repository.load();
  }

  void unarchive(String id) {
    _repository.unarchive(id);
    state = _repository.load();
  }
}
