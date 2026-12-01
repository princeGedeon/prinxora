import 'dart:convert';

import '../../planning/controllers/scheduler.dart';
import '../../workspace/models/workspace_item.dart';
import '../models/assistant_models.dart';

const assistantToolDefinitions = <Map<String, dynamic>>[
  {
    'name': 'propose_items',
    'description': 'Prepare goals, projects, tasks, notes or daily routines for human review. Never applies changes. Use at most one tool call per reply.',
    'parameters': {
      'type': 'object',
      'required': ['items'],
      'properties': {
        'items': {
          'type': 'array',
          'minItems': 1,
          'maxItems': 20,
          'items': {
            'type': 'object',
            'required': ['kind', 'title'],
            'properties': {
              'kind': {
                'type': 'string',
                'enum': ['goal', 'project', 'task', 'note', 'routine'],
              },
              'title': {'type': 'string'},
              'body': {'type': 'string'},
              'ref': {
                'type': 'string',
                'description': 'Optional short unique reference for linking new draft items.',
              },
              'project_ref': {
                'type': 'string',
                'description': 'Reference of a new project or a project ID from the selected context.',
              },
              'goal_ref': {
                'type': 'string',
                'description': 'Reference of a new goal or a goal ID from the selected context.',
              },
              'minutes': {'type': 'integer', 'minimum': 1, 'maximum': 1440},
              'priority': {'type': 'integer', 'minimum': 0, 'maximum': 2},
              'start': {
                'type': 'string',
                'description': 'ISO8601, only when requested. Omit otherwise.',
              },
              'due': {
                'type': 'string',
                'description': 'ISO8601, only when requested. Omit otherwise.',
              },
            },
          },
        },
      },
    },
  },
  {
    'name': 'propose_schedule',
    'description': 'Use the local deterministic scheduler to prepare time slots for selected existing tasks. Never changes deadlines or saves without approval.',
    'parameters': {
      'type': 'object',
      'required': ['task_ids', 'from_date'],
      'properties': {
        'task_ids': {
          'type': 'array',
          'minItems': 1,
          'maxItems': 20,
          'items': {'type': 'string'},
        },
        'from_date': {
          'type': 'string',
          'description': 'Start date YYYY-MM-DD. Confirm missing availability with the user.',
        },
      },
    },
  },
];

class AssistantTools {
  AssistantTools({
    required this.items,
    required this.allowedIds,
    required this.preferences,
    DateTime? now,
  }) : now = now ?? DateTime.now();
  final List<WorkspaceItem> items;
  final Set<String> allowedIds;
  final Map<String, String> preferences;
  final DateTime now;

  String selectedContext() {
    final selected = items
        .where((i) => allowedIds.contains(i.id) && i.status != 'archived')
        .take(30);
    final data = selected.map((i) {
      final value = i.toJson();
      value['body'] = i.body.length <= 1200
          ? i.body
          : '${i.body.substring(0, 1200)}…';
      return value;
    }).toList();
    final encoded = jsonEncode(data);
    if (encoded.length > 36000) {
      throw const AiFailure(
        'Sélection trop volumineuse. Choisissez moins d’éléments.',
      );
    }
    return encoded;
  }

  AssistantProposal prepare(AiToolCall call) {
    try {
      return switch (call.name) {
        'propose_items' => _items(call.arguments),
        'propose_schedule' => _schedule(call.arguments),
        _ => throw const AiFailure(
          'Outil non autorisé. Aucune modification effectuée.',
        ),
      };
    } on AiFailure {
      rethrow;
    } catch (_) {
      throw const AiFailure(
        'La proposition contient des champs ou des relations invalides. Rien n’a été enregistré.',
      );
    }
  }

  AssistantProposal _items(Map<String, dynamic> args) {
    final raw = args['items'] as List;
    if (raw.isEmpty || raw.length > 20) {
      throw const AiFailure(
        'Une proposition doit contenir de 1 à 20 éléments.',
      );
    }
    final drafts = <(WorkspaceItem, Map<String, dynamic>)>[];
    final refs = <String, WorkspaceItem>{};
    final known = {
      for (final item in items.where((i) => allowedIds.contains(i.id)))
        item.id: item,
    };
    for (final entry in raw) {
      final data = Map<String, dynamic>.from(entry as Map);
      if (data.keys.any(
        (key) => ![
          'kind',
          'title',
          'body',
          'ref',
          'project_ref',
          'goal_ref',
          'minutes',
          'priority',
          'start',
          'due',
        ].contains(key),
      )) {
        throw const FormatException('Unknown field');
      }
      final kind = ItemKind.values.byName(data['kind'] as String);
      if (kind == ItemKind.event) {
        throw const FormatException('Use schedule tool');
      }
      final title = data['title'] as String,
          body = data['body'] as String? ?? '';
      if (body.length > 12000) {
        throw const FormatException('Body too long');
      }
      final item = WorkspaceItem(
        kind: kind,
        title: title,
        body: body,
        minutes: data['minutes'] as int? ?? 25,
        priority: data['priority'] as int? ?? 1,
        start: data['start'] == null
            ? null
            : DateTime.parse(data['start'] as String).toLocal(),
        due: data['due'] == null
            ? null
            : DateTime.parse(data['due'] as String).toLocal(),
      );
      item.validate();
      final reference = data['ref'] as String?;
      if (reference != null) {
        if (reference.isEmpty ||
            reference.length > 60 ||
            refs.containsKey(reference) ||
            known.containsKey(reference)) {
          throw const FormatException('Duplicate reference');
        }
        refs[reference] = item;
      }
      drafts.add((item, data));
    }
    String? link(Object? reference, ItemKind kind) {
      if (reference == null || reference == '') {
        return null;
      }
      final target = refs[reference] ?? known[reference];
      if (target?.kind != kind) {
        throw const FormatException('Invalid reference');
      }
      return target!.id;
    }

    final result = drafts.map((draft) {
      final project = link(draft.$2['project_ref'], ItemKind.project);
      final goal = link(draft.$2['goal_ref'], ItemKind.goal);
      if ((draft.$1.kind == ItemKind.goal &&
              (project != null || goal != null)) ||
          (draft.$1.kind == ItemKind.project && project != null)) {
        throw const FormatException('Invalid hierarchy');
      }
      return WorkspaceItem.fromJson({
        ...draft.$1.toJson(),
        'projectId': project,
        'goalId': goal,
      });
    }).toList();
    return AssistantProposal(
      result,
      '${result.length} élément(s) proposé(s). Rien n’est encore enregistré.',
    );
  }

  AssistantProposal _schedule(Map<String, dynamic> args) {
    final ids = (args['task_ids'] as List).cast<String>().toSet();
    final from = args['from_date'] as String;
    final date = DateTime.parse(from);
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(from) ||
        date.toIso8601String().substring(0, 10) != from ||
        ids.isEmpty ||
        ids.length > 20 ||
        ids.any((id) => !allowedIds.contains(id)) ||
        ids.any(
          (id) => !items.any(
            (i) =>
                i.id == id && i.kind == ItemKind.task && i.status != 'archived',
          ),
        )) {
      throw const AiFailure(
        'Choisissez des tâches existantes dans le contexte partagé et une date valide.',
      );
    }
    final hour = (int.tryParse(preferences['startHour'] ?? '') ?? 9).clamp(
      0,
      23,
    );
    final hours = (int.tryParse(preferences['workdayHours'] ?? '') ?? 6).clamp(
      1,
      24 - hour,
    );
    final proposal = Scheduler().propose(
      items: items
          .where((i) => ids.contains(i.id) || i.kind == ItemKind.event)
          .toList(),
      from: date,
      now: now,
      startHour: hour,
      availableHours: hours,
    );
    if (proposal.slots.isEmpty) {
      throw const AiFailure(
        'Aucun créneau compatible. Vérifiez les dates et disponibilités.',
      );
    }
    return AssistantProposal(
      proposal.slots,
      '${proposal.slots.length} créneau(x) proposé(s), ${proposal.unplaced} tâche(s) non placée(s). Échéances inchangées.',
    );
  }
}
