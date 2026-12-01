import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/widgets/components.dart';
import '../../workspace/models/workspace_item.dart';
import '../../workspace/views/workspace_widgets.dart';
import '../controllers/assistant_controller.dart';
import '../models/assistant_models.dart';

class AssistantProposalDialog extends ConsumerStatefulWidget {
  const AssistantProposalDialog({super.key, required this.proposal});
  final AssistantProposal proposal;
  @override
  ConsumerState<AssistantProposalDialog> createState() =>
      _AssistantProposalDialogState();
}

class _AssistantProposalDialogState
    extends ConsumerState<AssistantProposalDialog> {
  late final List<List<TextEditingController>> inputs;
  @override
  void initState() {
    super.initState();
    inputs = widget.proposal.items
        .map(
          (i) => [
            i.title,
            i.body,
            i.start?.toIso8601String() ?? '',
            i.due?.toIso8601String() ?? '',
          ].map((text) => TextEditingController(text: text)).toList(),
        )
        .toList();
  }

  @override
  void dispose() {
    for (final row in inputs) {
      for (final controller in row) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Relire et modifier'.tr(context)),
    content: SizedBox(
      width: 740,
      height: 510,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Vérifiez les titres, le contenu et les dates. L’enregistrement créera ces éléments dans le profil courant.'
                .tr(context),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: inputs.length,
              itemBuilder: (context, index) {
                final item = widget.proposal.items[index],
                    fields = inputs[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Panel(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '${index + 1}. ${item.kind.label.tr(context)}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: fields[0],
                          maxLength: 500,
                          decoration: InputDecoration(
                            labelText: 'Titre'.tr(context),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: fields[1],
                          minLines: 2,
                          maxLines: 6,
                          maxLength: 12000,
                          decoration: InputDecoration(
                            labelText: 'Description et notes'.tr(context),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: fields[2],
                          decoration: const InputDecoration(
                            labelText: 'Début ISO8601 (facultatif)',
                            hintText: '2026-12-01T09:00:00',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: fields[3],
                          decoration: const InputDecoration(
                            labelText: 'Fin / échéance ISO8601 (facultatif)',
                          ),
                        ),
                        if (item.projectId != null || item.goalId != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              'Liens : ${item.projectId ?? ''} ${item.goalId ?? ''}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text('Retour'.tr(context)),
      ),
      FilledButton(
        onPressed: () => perform(context, () {
          final edited = <WorkspaceItem>[];
          for (var index = 0; index < inputs.length; index++) {
            final values = inputs[index];
            DateTime? parse(String value) =>
                value.trim().isEmpty ? null : DateTime.parse(value.trim());
            edited.add(
              WorkspaceItem.fromJson({
                ...widget.proposal.items[index].toJson(),
                'title': values[0].text.trim(),
                'body': values[1].text,
                'start': parse(values[2].text)?.toUtc().toIso8601String(),
                'due': parse(values[3].text)?.toUtc().toIso8601String(),
              }),
            );
          }
          ref.read(assistantControllerProvider.notifier).applyProposal(edited);
          Navigator.pop(context);
        }),
        child: Text('Valider et enregistrer'.tr(context)),
      ),
    ],
  );
}
