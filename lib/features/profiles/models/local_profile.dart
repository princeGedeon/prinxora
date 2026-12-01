class LocalProfile {
  const LocalProfile({
    required this.id,
    required this.name,
    required this.color,
    required this.avatar,
    required this.databaseKey,
    this.archived = false,
  });
  final String id;
  final String name;
  final int color;
  final String avatar;

  /// Relative, validated path managed by the repository. Never user-entered.
  final String databaseKey;
  final bool archived;
}

class ProfileCatalog {
  ProfileCatalog({required List<LocalProfile> profiles, required this.activeId})
    : profiles = List.unmodifiable(profiles);
  final List<LocalProfile> profiles;
  final String activeId;
  LocalProfile get active =>
      profiles.firstWhere((p) => p.id == activeId && !p.archived);
  List<LocalProfile> get available =>
      profiles.where((p) => !p.archived).toList();
}

const profileColors = <int>[
  0xFF7861CC,
  0xFF247E6C,
  0xFFAD613A,
  0xFF315EAB,
  0xFF9E4274,
  0xFF727120,
];
const profileAvatars = <String>[
  'person',
  'science',
  'work',
  'school',
  'nature',
  'explore',
];
