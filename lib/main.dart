import 'dart:io';

import 'package:intl/date_symbol_data_local.dart';
import 'package:path_provider/path_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers.dart';
import 'app/profile_host.dart';
import 'features/profiles/controllers/profiles_controller.dart';
import 'features/profiles/repositories/profiles_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  try {
    final directory = await getApplicationSupportDirectory();
    await Directory(directory.path).create(recursive: true);
    final profiles = ProfilesRepository(directory.path);
    try {
      profiles.openSession(profiles.load().activeId).close();
    } catch (_) {
      profiles.close();
      rethrow;
    }
    runApp(
      ProviderScope(
        overrides: [
          profilesRepositoryProvider.overrideWith((ref) {
            ref.onDispose(profiles.close);
            return profiles;
          }),
          profilesEnabledProvider.overrideWithValue(true),
        ],
        child: const ProfileHost(),
      ),
    );
  } catch (error) {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: SelectableText(
                'Prinxora ne peut pas ouvrir son stockage local.\n'
                'Vérifiez les droits d’accès et l’espace disque, puis relancez.\n\n$error',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
