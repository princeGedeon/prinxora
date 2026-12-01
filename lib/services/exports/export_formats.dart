import 'dart:convert';

import '../../features/workspace/models/workspace_item.dart';

String csvExport(List<WorkspaceItem> items) {
  String cell(Object? value) {
    var text = value?.toString() ?? '';
    if (RegExp(r'^[\s]*[=+@-]').hasMatch(text)) {
      text = "'$text";
    }
    return '"${text.replaceAll('"', '""')}"';
  }

  return '\uFEFF${[
    ['id', 'type', 'titre', 'description', 'statut', 'priorité', 'début', 'échéance', 'minutes', 'projet', 'objectif'],
    ...items.map((i) => [i.id, i.kind.label, i.title, i.body, statusLabel(i.status), i.priority, i.start?.toIso8601String(), i.due?.toIso8601String(), i.minutes, i.projectId, i.goalId]),
  ].map((row) => row.map(cell).join(';')).join('\r\n')}';
}

String calendarExport(List<WorkspaceItem> items, {DateTime? now}) {
  String text(String value) => value
      .replaceAll('\\', '\\\\')
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll('\n', r'\n')
      .replaceAll(';', r'\;')
      .replaceAll(',', r'\,');
  String date(DateTime value) =>
      '${value.toUtc().toIso8601String().replaceAll('-', '').replaceAll(':', '').split('.').first.replaceAll('Z', '')}Z';
  // RFC 5545: fold at 75 UTF-8 octets without splitting a Unicode rune.
  String fold(String line) {
    final out = StringBuffer();
    var count = 0;
    for (final rune in line.runes) {
      final char = String.fromCharCode(rune);
      final bytes = utf8.encode(char).length;
      if (count + bytes > 75) {
        out.write('\r\n ');
        count = 1;
      }
      out.write(char);
      count += bytes;
    }
    return out.toString();
  }

  final lines = <String>[
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Prinxora//Local calendar//FR',
    'CALSCALE:GREGORIAN',
  ];
  for (final item in items.where(
    (i) =>
        i.status != 'archived' &&
        (i.kind == ItemKind.event || i.kind == ItemKind.task),
  )) {
    final event = item.kind == ItemKind.event;
    if (event ? item.start == null : item.due == null) {
      continue;
    }
    lines.addAll([
      event ? 'BEGIN:VEVENT' : 'BEGIN:VTODO',
      'UID:${item.id}@prinxora.local',
      'DTSTAMP:${date(now ?? DateTime.now())}',
      'SUMMARY:${text(item.title)}',
      'DESCRIPTION:${text(item.body)}',
      if (event) ...[
        'DTSTART:${date(item.start!)}',
        'DTEND:${date(item.due ?? item.start!.add(Duration(minutes: item.minutes)))}',
      ] else ...[
        'DUE:${date(item.due!)}',
        'STATUS:${item.done ? 'COMPLETED' : 'NEEDS-ACTION'}',
      ],
      event ? 'END:VEVENT' : 'END:VTODO',
    ]);
  }
  lines.add('END:VCALENDAR');
  return '${lines.map(fold).join('\r\n')}\r\n';
}
