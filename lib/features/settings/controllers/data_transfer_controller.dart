import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../services/backups/backup_service.dart';
import '../../../services/exports/export_formats.dart';
import '../../../services/exports/file_export_service.dart';
import '../../pomodoro/controllers/focus_controller.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../../profiles/controllers/profiles_controller.dart';
import '../../assistant/controllers/assistant_controller.dart';

final fileExportServiceProvider = Provider<FileExportService>(
  (ref) => FileExportService(),
);
final dataTransferControllerProvider = Provider<DataTransferController>(
  DataTransferController.new,
  dependencies: [
    workspaceControllerProvider,
    backupServiceProvider,
    focusControllerProvider,
    profileIdentityProvider,
    assistantControllerProvider,
  ],
);

class DataTransferController {
  DataTransferController(this.ref);
  final Ref ref;
  Future<ExportReceipt?> export(
    String extension, {
    WorkspaceItem? note,
  }) => ref.read(sessionActivityProvider).protect(() async {
    final items = ref.read(workspaceControllerProvider).items;
    final content = switch (extension) {
      'json' => ref.read(backupServiceProvider).encode(),
      'csv' => csvExport(items),
      'ics' => calendarExport(items),
      'md' when note != null => '# ${note.title}\n\n${note.body}\n',
      _ => throw const FormatException('Format non pris en charge.'),
    };
    final stamp = DateTime.now().toIso8601String().replaceAll(
      RegExp('[:.]'),
      '-',
    );
    return ref
        .read(fileExportServiceProvider)
        .save(
          'prinxora-${ref.read(profileIdentityProvider)?.id ?? 'local'}-$stamp.$extension',
          content,
          extension,
        );
  });

  Future<BackupPreview?> selectBackup() =>
      ref.read(sessionActivityProvider).protect(() async {
        final content = await ref
            .read(fileExportServiceProvider)
            .selectBackup();
        return content == null
            ? null
            : ref.read(backupServiceProvider).preview(content);
      });

  Future<String> restore(BackupPreview preview) =>
      ref.read(sessionActivityProvider).protect(() async {
        // Stop a pending response before the underlying workspace is replaced.
        ref.invalidate(assistantControllerProvider);
        final path = await ref.read(backupServiceProvider).restore(preview);
        ref.invalidate(focusControllerProvider);
        ref.read(workspaceControllerProvider.notifier).reload();
        return path;
      });
}
