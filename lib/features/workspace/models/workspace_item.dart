import 'package:uuid/uuid.dart';

enum ItemKind { goal, project, task, note, routine, event }

extension ItemKindLabel on ItemKind {
  String get label => switch (this) {
    ItemKind.goal => 'Objectif',
    ItemKind.project => 'Projet',
    ItemKind.task => 'Tâche',
    ItemKind.note => 'Note',
    ItemKind.routine => 'Routine',
    ItemKind.event => 'Créneau',
  };
}

class WorkspaceItem {
  WorkspaceItem({
    String? id,
    required this.kind,
    required this.title,
    this.body = '',
    this.status = 'todo',
    this.priority = 1,
    this.projectId,
    this.goalId,
    this.start,
    this.due,
    this.minutes = 25,
    DateTime? created,
  }) : id = id ?? const Uuid().v4(),
       created = created ?? DateTime.now().toUtc();

  final String id;
  final ItemKind kind;
  final String title;
  final String body;
  final String status;
  final int priority;
  final String? projectId;
  final String? goalId;
  final DateTime? start;
  final DateTime? due;
  final int minutes;
  final DateTime created;
  bool get done => status == 'done';

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'title': title,
    'body': body,
    'status': status,
    'priority': priority,
    'projectId': projectId,
    'goalId': goalId,
    'start': start?.toUtc().toIso8601String(),
    'due': due?.toUtc().toIso8601String(),
    'minutes': minutes,
    'created': created.toUtc().toIso8601String(),
  };
  factory WorkspaceItem.fromJson(Map<String, dynamic> json) {
    final item = WorkspaceItem(
      id: json['id'] as String,
      kind: ItemKind.values.byName(json['kind'] as String),
      title: json['title'] as String,
      body: json['body'] as String,
      status: json['status'] as String,
      priority: json['priority'] as int,
      projectId: json['projectId'] as String?,
      goalId: json['goalId'] as String?,
      start: json['start'] == null
          ? null
          : DateTime.parse(json['start'] as String).toLocal(),
      due: json['due'] == null
          ? null
          : DateTime.parse(json['due'] as String).toLocal(),
      minutes: json['minutes'] as int,
      created: DateTime.parse(json['created'] as String),
    );
    item.validate();
    return item;
  }
  void validate() {
    if (id.isEmpty ||
        title.trim().isEmpty ||
        title.length > 500 ||
        !['todo', 'doing', 'done', 'archived'].contains(status) ||
        priority < 0 ||
        priority > 2 ||
        minutes < 1 ||
        minutes > 1440 ||
        (kind == ItemKind.event && start == null) ||
        (kind == ItemKind.event &&
            start != null &&
            due != null &&
            !due!.isAfter(start!)) ||
        (start != null && due != null && due!.isBefore(start!)) ||
        projectId == id ||
        goalId == id) {
      throw const FormatException(
        'Élément invalide : vérifiez titre, dates et durée.',
      );
    }
  }

  WorkspaceItem withStatus(String value) =>
      WorkspaceItem.fromJson({...toJson(), 'status': value});
}

String statusLabel(String status) => switch (status) {
  'doing' => 'En cours',
  'done' => 'Terminé',
  'archived' => 'Archivé',
  _ => 'À faire',
};
DateTime dayOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);
