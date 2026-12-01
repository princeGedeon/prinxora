import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:prinxora/services/exports/file_export_service.dart';

void main() {
  late Directory temp;
  setUp(
    () => temp = Directory.systemTemp.createTempSync('prinxora-mobile-export-'),
  );
  tearDown(() => temp.deleteSync(recursive: true));

  test(
    'mobile shares exact portable UTF8 JSON with a stable filename',
    () async {
      ShareParams? sent;
      final service = FileExportService(
        mobile: true,
        temporaryDirectory: () async => temp,
        share: (params) async {
          sent = params;
          return const ShareResult('files', ShareResultStatus.success);
        },
      );
      const data = '{"format":"prinxora","title":"Recherche 🧪 é 中文"}';
      final result = await service.save('prinxora.json', data, 'json');
      expect(await sent!.files!.single.readAsString(), data);
      expect(sent!.files!.single.mimeType, 'application/json');
      expect(sent!.fileNameOverrides, ['prinxora.json']);
      expect(result!.path, isNull);
      expect(result.message, contains('Vérifiez son enregistrement'));
      expect(File(sent!.files!.single.path).existsSync(), isTrue);
    },
  );
  test('cancelling native share does not report an export success', () async {
    final service = FileExportService(
      mobile: true,
      temporaryDirectory: () async => temp,
      share: (_) async => const ShareResult('', ShareResultStatus.dismissed),
    );
    expect(await service.save('backup.json', '{}', 'json'), isNull);
  });
  test('unknown share result does not claim that a file was saved', () async {
    final service = FileExportService(
      mobile: true,
      temporaryDirectory: () async => temp,
      share: (_) async => const ShareResult('', ShareResultStatus.unavailable),
    );
    final result = await service.save('backup.json', '{}', 'json');
    expect(result!.message, contains('proposé au menu'));
    expect(result.message, isNot(contains('Fichier enregistré')));
  });
  test(
    'unsafe export filename cannot escape app-owned temporary folder',
    () async {
      final service = FileExportService(
        mobile: true,
        temporaryDirectory: () async => temp,
        share: (_) async => throw StateError('Should not share'),
      );
      await expectLater(
        service.save('../escape.json', '{}', 'json'),
        throwsFormatException,
      );
      expect(temp.listSync(), isEmpty);
    },
  );
  test('import filter includes the native iOS JSON identifier', () {
    expect(backupFileType.uniformTypeIdentifiers, contains('public.json'));
    expect(backupFileType.extensions, contains('json'));
    expect(backupFileType.mimeTypes, contains('application/json'));
  });
}
