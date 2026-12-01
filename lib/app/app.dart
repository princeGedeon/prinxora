import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../features/settings/controllers/appearance_controller.dart';
import '../features/settings/controllers/language_controller.dart';
import '../core/l10n/app_strings.dart';
import '../features/notifications/controllers/notification_controller.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class PrinxoraApp extends ConsumerWidget {
  const PrinxoraApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance = ref.watch(appearanceSettingsProvider);
    final language = ref.watch(languageProvider);
    ref.watch(reminderMonitorProvider);
    Intl.defaultLocale = language;
    return MaterialApp.router(
      title: 'Prinxora',
      debugShowCheckedModeBanner: false,
      locale: Locale(language),
      supportedLocales: AppStrings.supportedLocales,
      localizationsDelegates: const [
        AppStrings.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: AppTheme.build(Brightness.light, appearance: appearance),
      darkTheme: AppTheme.build(Brightness.dark, appearance: appearance),
      themeMode: switch (appearance.mode) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      },
      routerConfig: ref.watch(routerProvider),
    );
  }
}
