import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

class ExportReceipt {
  const ExportReceipt({required this.filename, this.path});
  final String filename;

  /// Null on mobile: the native share UI does not disclose the final save path.
  final String? path;
  String get message => path != null
      ? 'Fichier enregistré : $path'
      : 'Export « $filename » proposé au menu de partage. Vérifiez son enregistrement dans Fichiers ou dans la destination choisie.';
}

const backupFileType = XTypeGroup(
  label: 'Sauvegarde Prinxora',
  extensions: ['json'],
  mimeTypes: ['application/json'],
  uniformTypeIdentifiers: ['public.json'],
);

/// Native file IO only. The same UTF-8 bytes are exported on every platform.
class FileExportService {
  FileExportService({
    bool? mobile,
    Future<Directory> Function()? temporaryDirectory,
    Future<ShareResult> Function(ShareParams)? share,
  }) : _mobile = mobile ?? (Platform.isAndroid || Platform.isIOS),
       _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory,
       _share = share ?? SharePlus.instance.share;
  final bool _mobile;
  final Future<Directory> Function() _temporaryDirectory;
  final Future<ShareResult> Function(ShareParams) _share;

  Future<ExportReceipt?> save(
    String filename,
    String content,
    String extension,
  ) async {
    if (filename.isEmpty || RegExp(r'[\\/:\x00-\x1F]').hasMatch(filename)) {
      throw const FormatException('Nom de fichier invalide.');
    }
    final bytes = utf8.encode(content);
    if (_mobile) {
      final root = Directory(
        p.join((await _temporaryDirectory()).path, 'prinxora-exports'),
      );
      await root.create(recursive: true);
      await _removeExpiredExports(root);
      final folder = Directory(p.join(root.path, const Uuid().v4()));
      await folder.create();
      final file = File(p.join(folder.path, filename));
      await file.writeAsBytes(bytes, flush: true);
      final result = await _share(
        ShareParams(
          title: 'Exporter depuis Prinxora',
          subject: filename,
          files: [
            XFile(
              file.path,
              mimeType: switch (extension) {
                'json' => 'application/json',
                'csv' => 'text/csv',
                'ics' => 'text/calendar',
                _ => 'text/markdown',
              },
            ),
          ],
          fileNameOverrides: [filename],
        ),
      );
      // Do not delete immediately: the receiving app may still be reading.
      if (result.status == ShareResultStatus.dismissed) {
        return null;
      }
      return ExportReceipt(filename: filename);
    }
    final location = await getSaveLocation(
      suggestedName: filename,
      acceptedTypeGroups: [
        XTypeGroup(label: 'Prinxora .$extension', extensions: [extension]),
      ],
    );
    if (location == null) {
      return null;
    }
    await File(location.path).writeAsBytes(bytes, flush: true);
    return ExportReceipt(filename: filename, path: location.path);
  }

  Future<void> _removeExpiredExports(Directory root) async {
    final threshold = DateTime.now().subtract(const Duration(hours: 24));
    await for (final entity in root.list(followLinks: false)) {
      if (entity is! Directory ||
          !RegExp(r'^[0-9a-f-]{36}$').hasMatch(p.basename(entity.path))) {
        continue;
      }
      final info = await entity.stat();
      if (info.modified.isBefore(threshold)) {
        try {
          await entity.delete(recursive: true);
        } on FileSystemException {
          /* A receiving app may hold a file open. */
        }
      }
    }
  }

  Future<String?> selectBackup() async {
    final file = await openFile(acceptedTypeGroups: [backupFileType]);
    if (file == null) {
      return null;
    }
    if (await file.length() > 25 * 1024 * 1024) {
      throw const FormatException('Fichier trop volumineux (maximum 25 Mo).');
    }
    return file.readAsString();
  }
}
