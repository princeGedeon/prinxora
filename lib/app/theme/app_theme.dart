import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../features/settings/models/appearance_settings.dart';
import 'workspace_style.dart';

abstract final class AppTheme {
  static ThemeData build(
    Brightness brightness, {
    AppearanceSettings appearance = const AppearanceSettings(),
  }) {
    final dark = brightness == Brightness.dark;
    final palette = appearance.palette;
    final seed = Color(appearance.customAccent ?? palette.seed);
    final base = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    final companion = ColorScheme.fromSeed(
      seedColor: Color(palette.accent),
      brightness: brightness,
    );
    final surface = Color(dark ? palette.darkSurface : palette.lightSurface);
    final scheme = base.copyWith(
      secondary: companion.primary,
      onSecondary: companion.onPrimary,
      secondaryContainer: companion.primaryContainer,
      onSecondaryContainer: companion.onPrimaryContainer,
      surface: surface,
      surfaceContainerLow: dark
          ? Color.alphaBlend(base.primary.withValues(alpha: .055), surface)
          : Colors.white,
      surfaceContainer: Color.alphaBlend(
        base.primary.withValues(alpha: dark ? .10 : .065),
        surface,
      ),
    );
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      extensions: [WorkspaceStyle(palette.radius)],
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: Platform.isWindows ? 'Segoe UI' : null,
      dividerColor: scheme.outline,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(palette.radius / 2 + 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(palette.radius / 2 + 2),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(palette.radius / 2 + 2),
          ),
        ),
      ),
    );
    final headline = theme.textTheme.headlineMedium!;
    return theme.copyWith(
      textTheme: theme.textTheme.copyWith(
        headlineMedium: headline.copyWith(
          fontFamily: palette.id == 'terre_indigo'
              ? 'Georgia'
              : palette.id == 'neo'
              ? 'Consolas'
              : headline.fontFamily,
          fontFamilyFallback: palette.id == 'terre_indigo'
              ? const ['Noto Serif', 'serif']
              : palette.id == 'neo'
              ? const ['monospace']
              : headline.fontFamilyFallback,
          letterSpacing: palette.id == 'neo' ? -1.2 : -.4,
        ),
      ),
    );
  }
}
