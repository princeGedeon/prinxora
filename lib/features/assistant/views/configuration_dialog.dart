import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/widgets/components.dart';
import '../controllers/assistant_controller.dart';
import '../models/assistant_models.dart';

class AssistantConfigurationDialog extends ConsumerStatefulWidget {
  const AssistantConfigurationDialog({super.key});
  @override
  ConsumerState<AssistantConfigurationDialog> createState() =>
      _AssistantConfigurationDialogState();
}

class _AssistantConfigurationDialogState
    extends ConsumerState<AssistantConfigurationDialog> {
  late AiProvider provider;
  late final TextEditingController endpoint, model;
  final keyInput = TextEditingController();
  bool working = false, reveal = false, tested = false;
  late bool allowInsecureLan;
  String? error;
  @override
  void initState() {
    super.initState();
    final config = ref.read(assistantControllerProvider).configuration;
    provider = config.provider;
    endpoint = TextEditingController(text: config.endpoint);
    model = TextEditingController(text: config.model);
    allowInsecureLan = config.allowInsecureLan;
  }

  @override
  void dispose() {
    endpoint.dispose();
    model.dispose();
    keyInput.clear();
    keyInput.dispose();
    super.dispose();
  }

  Future<void> save({bool test = false}) async {
    if (working) {
      return;
    }
    final config = AiConfiguration(
      provider: provider,
      endpoint: endpoint.text.trim(),
      model: model.text.trim(),
      allowInsecureLan: allowInsecureLan,
    );
    try {
      config.validate(requireModel: false);
    } catch (e) {
      setState(
        () => error = e is AiFailure ? e.message : 'Configuration invalide.',
      );
      return;
    }
    final previous = ref.read(assistantControllerProvider);
    if (previous.messages.isNotEmpty &&
        (previous.configuration.provider != config.provider ||
            previous.configuration.canonicalEndpoint !=
                config.canonicalEndpoint)) {
      final yes = await confirm(
        context,
        'Changer de fournisseur ?',
        'Lors du prochain envoi, l’historique de cette conversation sera transmis au nouveau fournisseur. Effacez la conversation si vous ne le souhaitez pas.',
      );
      if (!yes || !mounted) {
        return;
      }
    }
    setState(() {
      working = true;
      error = null;
    });
    try {
      final controller = ref.read(assistantControllerProvider.notifier);
      await controller.saveConfiguration(config, keyInput.text);
      keyInput.clear();
      if (!mounted) {
        return;
      }
      if (test) {
        await controller.testConnection();
        if (mounted) {
          setState(() => tested = true);
        }
      } else {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is AiFailure
              ? e.message
              : 'Impossible d’enregistrer la configuration sécurisée.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => working = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assistantControllerProvider);
    return AlertDialog(
      title: Text('Configurer l’IA'.tr(context)),
      content: SizedBox(
        width: 620,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Votre abonnement au chat d’un fournisseur ne comprend pas forcément son API. Utilisez une clé API personnelle et vérifiez ses tarifs.'
                    .tr(context),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<AiProvider>(
                initialValue: provider,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Fournisseur'.tr(context),
                ),
                items: AiProvider.values
                    .map(
                      (p) => DropdownMenuItem(value: p, child: Text(p.label)),
                    )
                    .toList(),
                onChanged: working
                    ? null
                    : (p) => setState(() {
                        provider = p!;
                        endpoint.text = p.defaultEndpoint;
                        model.clear();
                        keyInput.clear();
                        tested = false;
                        allowInsecureLan = false;
                      }),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: endpoint,
                readOnly:
                    provider != AiProvider.compatible &&
                    provider != AiProvider.ollama,
                enabled: !working,
                decoration: InputDecoration(
                  labelText: 'URL de base'.tr(context),
                  helperText: provider == AiProvider.ollama
                      ? 'Exemple : http://192.168.1.20:11434/v1'
                      : 'HTTPS requis, sauf réseau local autorisé. Aucun secret dans l’URL.',
                ),
              ),
              if (provider == AiProvider.ollama ||
                  provider == AiProvider.compatible) ...[
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: allowInsecureLan,
                  onChanged: working
                      ? null
                      : (v) => setState(() => allowInsecureLan = v!),
                  title: const Text(
                    'Autoriser HTTP sur un réseau privé de confiance',
                  ),
                  subtitle: const Text(
                    'Échanges non chiffrés. Vos messages et une éventuelle clé sont visibles sur ce réseau. HTTPS reste recommandé.',
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: model,
                enabled: !working,
                decoration: InputDecoration(
                  labelText: 'Identifiant du modèle'.tr(context),
                  hintText: 'Copiez un identifiant depuis votre fournisseur.'
                      .tr(context),
                ),
              ),
              if (state.models.isNotEmpty &&
                  state.configuration.provider == provider &&
                  state.configuration.canonicalEndpoint ==
                      endpoint.text.trim().replaceFirst(
                        RegExp(r'/+$'),
                        '',
                      )) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  key: ValueKey(state.models.join(',')),
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Modèles annoncés par le service'.tr(context),
                  ),
                  items: state.models
                      .take(100)
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(m, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: working
                      ? null
                      : (m) => setState(() => model.text = m!),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: keyInput,
                enabled: !working,
                obscureText: !reveal,
                autocorrect: false,
                enableSuggestions: false,
                enableIMEPersonalizedLearning: false,
                decoration: InputDecoration(
                  labelText: provider == AiProvider.ollama
                      ? 'Clé facultative (Ollama)'
                      : 'Clé API personnelle'.tr(context),
                  helperText: 'Laissez vide pour conserver la clé de ce fournisseur et de cette URL.'
                      .tr(context),
                  suffixIcon: IconButton(
                    tooltip: 'Afficher ou masquer la clé'.tr(context),
                    onPressed: () => setState(() => reveal = !reveal),
                    icon: Icon(
                      reveal
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'La clé reste dans le coffre sécurisé de l’OS, séparée de SQLite et des exports. Aucun test réseau sans votre action.'
                    .tr(context),
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: working ? null : () => save(test: true),
                child: Text('Enregistrer et tester la connexion'.tr(context)),
              ),
              if (tested && state.error == null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    'Connexion validée : ${state.models.length} modèle(s) annoncé(s). Vérifiez que le modèle choisi accepte le chat.',
                  ),
                ),
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    state.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: working
                    ? null
                    : () async {
                        final yes = await confirm(
                          context,
                          'Effacer les clés de ce profil ?',
                          'Les autres profils et vos tâches ne seront pas modifiés.',
                        );
                        if (!yes || !mounted) {
                          return;
                        }
                        try {
                          await ref
                              .read(assistantControllerProvider.notifier)
                              .forgetKeys();
                          keyInput.clear();
                        } catch (_) {
                          if (mounted) {
                            setState(
                              () => error =
                                  'Le coffre sécurisé n’a pas pu être modifié.',
                            );
                          }
                        }
                      },
                child: Text('Effacer les clés de ce profil'.tr(context)),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: working ? null : () => Navigator.pop(context),
          child: Text('Annuler'.tr(context)),
        ),
        FilledButton(
          onPressed: working ? null : () => save(),
          child: Text(
            working ? 'Enregistrement…'.tr(context) : 'Enregistrer'.tr(context),
          ),
        ),
      ],
    );
  }
}
