import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../core/database/local_database.dart';
import '../../../core/database/profile_registry.dart';
import '../models/local_profile.dart';

class ProfileSession {
  ProfileSession(this.profile, this.database, this.path);
  final LocalProfile profile;
  final LocalDatabase database;
  final String path;
  void close() => database.close();
}

class ProfilesRepository {
  ProfilesRepository(String supportPath)
    : rootPath = p.normalize(p.absolute(supportPath)) {
    Directory(rootPath).createSync(recursive: true);
    _registry = ProfileRegistry(p.join(rootPath, 'profiles.sqlite'));
    if (_registry.profiles.isEmpty) {
      // Adopt the existing file in place: no copy, rename or destructive migration.
      const initial = LocalProfile(
        id: 'default',
        name: 'Mon espace',
        color: 0xFF7861CC,
        avatar: 'person',
        databaseKey: 'prinxora.sqlite',
      );
      LocalDatabase(p.join(rootPath, initial.databaseKey)).close();
      _registry.transaction(() {
        _registry.insert(initial);
        _registry.setActive(initial.id);
      });
    }
    final all = _registry.profiles;
    if (!all.any((p) => p.id == _registry.activeId && !p.archived)) {
      final available = all.where((p) => !p.archived).toList();
      if (available.isEmpty) {
        _registry.close();
        throw StateError('Aucun profil actif : registre à vérifier.');
      }
      _registry.setActive(available.first.id);
    }
  }
  final String rootPath;
  late final ProfileRegistry _registry;
  ProfileCatalog load() => ProfileCatalog(
    profiles: _registry.profiles,
    activeId: _registry.activeId!,
  );

  String databasePath(LocalProfile profile) {
    final key = p.normalize(profile.databaseKey);
    final path = p.normalize(p.join(rootPath, key));
    if (p.isAbsolute(profile.databaseKey) ||
        !p.isWithin(rootPath, path) ||
        !path.endsWith('.sqlite')) {
      throw const FormatException('Chemin de profil invalide.');
    }
    return path;
  }

  LocalProfile _find(String id) => load().profiles.firstWhere(
    (p) => p.id == id,
    orElse: () => throw StateError('Profil introuvable.'),
  );

  ProfileSession openSession(String id) {
    final profile = _find(id);
    if (profile.archived) {
      throw StateError('Restaurez ce profil avant de l’ouvrir.');
    }
    final path = databasePath(profile);
    // Missing files of established profiles must never silently become empty DBs.
    if (!File(path).existsSync()) {
      throw FileSystemException(
        'La base du profil est introuvable. Restaurez le fichier avant de continuer.',
        path,
      );
    }
    final db = LocalDatabase(path);
    return ProfileSession(profile, db, path);
  }

  LocalProfile create(
    String name, {
    int color = 0xFF7861CC,
    String avatar = 'person',
  }) {
    _validate(name, color, avatar);
    final id = const Uuid().v4();
    final profile = LocalProfile(
      id: id,
      name: name.trim(),
      color: color,
      avatar: avatar,
      databaseKey: p.join('profiles', id, 'prinxora.sqlite'),
    );
    final path = databasePath(profile);
    Directory(p.dirname(path)).createSync(recursive: true);
    final db = LocalDatabase(path);
    try {
      db.setSetting('name', name.trim());
    } finally {
      db.close();
    }
    _registry.insert(profile);
    return profile;
  }

  void activate(String id) {
    if (id == load().activeId) {
      return;
    }
    // Validate target before persisting selection. A broken DB cannot replace the current session.
    final probe = openSession(id);
    probe.close();
    _registry.setActive(id);
  }

  void edit(String id, String name, int color, String avatar) {
    _validate(name, color, avatar);
    final old = _find(id);
    _registry.update(
      LocalProfile(
        id: old.id,
        name: name.trim(),
        color: color,
        avatar: avatar,
        databaseKey: old.databaseKey,
        archived: old.archived,
      ),
    );
  }

  void archive(String id) {
    final catalog = load();
    if (id == catalog.activeId) {
      throw StateError('Passez à un autre profil avant d’archiver celui-ci.');
    }
    final old = _find(id);
    _registry.update(
      LocalProfile(
        id: old.id,
        name: old.name,
        color: old.color,
        avatar: old.avatar,
        databaseKey: old.databaseKey,
        archived: true,
      ),
    );
  }

  void unarchive(String id) {
    final old = _find(id);
    _registry.update(
      LocalProfile(
        id: old.id,
        name: old.name,
        color: old.color,
        avatar: old.avatar,
        databaseKey: old.databaseKey,
      ),
    );
  }

  void _validate(String name, int color, String avatar) {
    if (name.trim().isEmpty ||
        name.trim().length > 60 ||
        !profileColors.contains(color) ||
        !profileAvatars.contains(avatar)) {
      throw const FormatException(
        'Nom de 1 à 60 caractères, couleur et avatar valides requis.',
      );
    }
  }

  void close() => _registry.close();
}
