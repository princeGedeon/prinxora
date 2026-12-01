import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/widgets/components.dart';
import '../../workspace/views/workspace_widgets.dart';
import '../controllers/assistant_controller.dart';
import '../models/assistant_models.dart';
import 'configuration_dialog.dart';
import 'context_dialog.dart';
import 'proposal_dialog.dart';

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});
  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final input = TextEditingController();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(assistantControllerProvider.notifier).refreshKeyStatus();
      }
    });
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assistantControllerProvider);
    final controller = ref.read(assistantControllerProvider.notifier);
    final count = state.selectedIds.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeading(
          'Assistant',
          'Discutez ou préparez des actions à vérifier avant de les enregistrer.',
          action: OutlinedButton.icon(
            onPressed: state.busy || state.proposal != null
                ? null
                : () => showDialog<void>(
                    context: context,
                    builder: (_) => const AssistantConfigurationDialog(),
                  ),
            icon: const Icon(Icons.key_outlined),
            label: Text('Configurer l’IA'.tr(context)),
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SegmentedButton<AssistantMode>(
                      segments: [
                        ButtonSegment(
                          value: AssistantMode.discussion,
                          label: Text('Discussion'.tr(context)),
                        ),
                        ButtonSegment(
                          value: AssistantMode.guided,
                          label: Text('Travail guidé'.tr(context)),
                        ),
                      ],
                      selected: {state.mode},
                      onSelectionChanged: state.busy || state.proposal != null
                          ? null
                          : (v) => controller.setMode(v.first),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: state.busy
                        ? null
                        : () => showDialog<void>(
                            context: context,
                            builder: (_) => const AssistantContextDialog(),
                          ),
                    icon: const Icon(Icons.library_add_check_outlined),
                    label: Text(
                      'Contexte partagé : {count}'.tr(context, {
                        'count': count,
                      }),
                    ),
                  ),
                  TextButton(
                    onPressed: state.busy || state.messages.isEmpty
                        ? null
                        : () async {
                            final yes = await confirm(
                              context,
                              'Effacer cette conversation ?',
                              'Les projets et tâches ne seront pas supprimés.',
                            );
                            if (yes && mounted) {
                              controller.clearHistory();
                            }
                          },
                    child: Text('Effacer la conversation'.tr(context)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '${state.configuration.provider.label} · ${state.configuration.model.isEmpty ? 'Modèle à choisir'.tr(context) : state.configuration.model} · ${state.hasKey
                    ? 'Clé enregistrée'.tr(context)
                    : state.configuration.local || state.configuration.provider == AiProvider.ollama
                    ? 'Service local'.tr(context)
                    : 'Clé à configurer'.tr(context)}',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 10),
              SelectableText(
                state.configuration.canonicalEndpoint,
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 10),
              Text(
                'Seuls vos messages, l’historique de cette conversation et les éléments sélectionnés sont envoyés. Les appels peuvent être facturés par votre fournisseur.'
                    .tr(context),
              ),
              if (state.mode == AssistantMode.guided) ...[
                const SizedBox(height: 8),
                Text(
                  'Aucune modification sans votre validation.'.tr(context),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (state.models.isNotEmpty) ...[
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            key: ValueKey(
              '${state.configuration.provider.name}/${state.configuration.model}',
            ),
            initialValue: state.models.contains(state.configuration.model)
                ? state.configuration.model
                : null,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Changer de modèle'.tr(context),
            ),
            items: state.models
                .map(
                  (m) => DropdownMenuItem(
                    value: m,
                    child: Text(m, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: state.busy || state.proposal != null
                ? null
                : (m) => perform(context, () => controller.selectModel(m!)),
          ),
        ],
        const SizedBox(height: 20),
        if (state.messages.isEmpty)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Par quoi commencer ?'.tr(context),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  'Configurez votre fournisseur et votre modèle, puis expliquez ce dont vous avez besoin. La clé reste dans le coffre sécurisé de cet appareil.'
                      .tr(context),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final prompt in [
                      'Aide-moi à clarifier mes priorités.',
                      'Pose-moi des questions pour structurer un projet.',
                      'Préparons le bilan de mes activités sélectionnées.',
                    ])
                      ActionChip(
                        label: Text(prompt.tr(context)),
                        onPressed: () {
                          input.text = prompt.tr(context);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        for (final message in state.messages)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Align(
              alignment: message.role == 'user'
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: Panel(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (message.role == 'user' ? 'Vous' : 'Assistant').tr(
                          context,
                        ),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(message.text),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (state.proposal != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Proposition à vérifier'.tr(context),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(state.proposal!.summary),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.icon(
                        onPressed: () => showDialog<void>(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => AssistantProposalDialog(
                            proposal: state.proposal!,
                          ),
                        ),
                        icon: const Icon(Icons.fact_check_outlined),
                        label: Text('Relire et modifier'.tr(context)),
                      ),
                      TextButton(
                        onPressed: controller.rejectProposal,
                        child: Text('Refuser'.tr(context)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        if (state.busy) ...[
          const LinearProgressIndicator(),
          const SizedBox(height: 12),
        ],
        if (state.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              state.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        TextField(
          controller: input,
          minLines: 2,
          maxLines: 7,
          maxLength: 6000,
          enabled: !state.busy && state.proposal == null,
          decoration: InputDecoration(
            labelText: 'Votre message'.tr(context),
            hintText: 'Expliquez votre besoin, sans coller de clé API.'.tr(
              context,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: state.busy || state.proposal != null
                  ? null
                  : () {
                      final message = input.text;
                      if (message.trim().isEmpty) {
                        return;
                      }
                      input.clear();
                      controller.send(message);
                    },
              icon: const Icon(Icons.send_outlined),
              label: Text('Envoyer'.tr(context)),
            ),
            if (state.busy)
              OutlinedButton(
                onPressed: controller.cancel,
                child: Text('Annuler'.tr(context)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Discussion et propositions classiques restent locales tant que vous n’appuyez pas sur Envoyer ou Tester la connexion.'
              .tr(context),
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}
