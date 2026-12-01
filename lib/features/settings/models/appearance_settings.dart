class AppPalette {
  const AppPalette(
    this.id,
    this.name,
    this.description,
    this.seed,
    this.accent,
    this.lightSurface,
    this.darkSurface,
  );
  final String id, name, description;
  final int seed, accent, lightSurface, darkSurface;
  double get radius => switch (id) {
    'terre_indigo' => 22,
    'foret_cuivre' => 14,
    'soleil_ocean' => 26,
    'neo' => 5,
    _ => 16,
  };
}

const appPalettes = <AppPalette>[
  AppPalette(
    'prinxora',
    'Classique',
    'Ardoise, lavande et vert doux.',
    0xFF7861CC,
    0xFF247E6C,
    0xFFF5F6FA,
    0xFF171D2C,
  ),
  AppPalette(
    'terre_indigo',
    'Afro',
    'Indigo profond, terre cuite et sable.',
    0xFF4B4AA0,
    0xFFA65A38,
    0xFFF8F3ED,
    0xFF201D2C,
  ),
  AppPalette(
    'foret_cuivre',
    'Forêt',
    'Vert forestier, cuivre et nuances végétales.',
    0xFF26715D,
    0xFFA75B38,
    0xFFF2F6F1,
    0xFF172721,
  ),
  AppPalette(
    'soleil_ocean',
    'Océan',
    'Bleu océan, ocre solaire et lumière douce.',
    0xFF096C8F,
    0xFFA15E00,
    0xFFF4F7FA,
    0xFF132631,
  ),
  AppPalette(
    'neo',
    'Néo',
    'Violet électrique et turquoise, sur un fond net.',
    0xFF5154BD,
    0xFF007C83,
    0xFFF3F4FC,
    0xFF171B2C,
  ),
];

class AppearanceSettings {
  const AppearanceSettings({
    this.paletteId = 'prinxora',
    this.mode = 'system',
    this.customAccent,
  });
  final String paletteId, mode;
  final int? customAccent;
  AppPalette get palette => appPalettes.firstWhere(
    (p) => p.id == paletteId,
    orElse: () => appPalettes.first,
  );
  factory AppearanceSettings.fromPreferences(Map<String, String> preferences) {
    final mode = preferences['theme'];
    final hex = preferences['accentColor'] ?? '';
    return AppearanceSettings(
      paletteId: appPalettes.any((p) => p.id == preferences['palette'])
          ? preferences['palette']!
          : 'prinxora',
      mode: ['system', 'dark', 'light'].contains(mode) ? mode! : 'system',
      customAccent: RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)
          ? 0xFF000000 | int.parse(hex, radix: 16)
          : null,
    );
  }
}
