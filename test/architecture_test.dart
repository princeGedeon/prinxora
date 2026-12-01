import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('views do not access SQLite or perform filesystem operations', () {
    final files = Directory('lib/features')
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (f) =>
              f.path.replaceAll('\\', '/').contains('/views/') &&
              f.path.endsWith('.dart'),
        );
    for (final file in files) {
      final source = file.readAsStringSync();
      expect(source, isNot(contains("import 'dart:io'")), reason: file.path);
      expect(source, isNot(contains('package:sqlite3')), reason: file.path);
      expect(source, isNot(contains('local_database.dart')), reason: file.path);
      expect(source, isNot(contains('file_selector')), reason: file.path);
      expect(source, isNot(contains('.db.')), reason: file.path);
    }
  });
  test('only the database layer imports the SQLite driver', () {
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      if (file.readAsStringSync().contains('package:sqlite3/')) {
        expect(
          file.path.replaceAll('\\', '/'),
          startsWith('lib/core/database/'),
        );
      }
    }
  });
}
