import 'package:material_ui/material_ui.dart';

import '../../workspace/models/workspace_item.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../../core/widgets/components.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/widgets/brand_mark.dart';
import '../controllers/proposal_builder.dart';
import '../../profiles/views/profiles_dialog.dart';
import '../../settings/views/language_panel.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({
    super.key,
    required this.store,
    required this.onFinished,
    this.reconfigure = false,
  });
  final WorkspaceController store;
  final VoidCallback onFinished;
  final bool reconfigure;
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  final name = TextEditingController();
  final contextText = TextEditingController();
  final goals = TextEditingController();
  final projects = TextEditingController();
  final tasks = TextEditingController();
  int step = 0;
  List<WorkspaceItem> proposal = [];
  String? error;
  @override
  void initState() {
    super.initState();
    name.text = widget.store.name;
  }

  @override
  void dispose() {
    for (final c in [name, contextText, goals, projects, tasks]) {
      c.dispose();
    }
    super.dispose();
  }

  void finish({bool skip = false}) {
    try {
      widget.store.completeOnboarding(name.text.trim(), skip ? [] : proposal);
      widget.onFinished();
    } catch (e) {
      setState(() => error = 'Configuration non enregistrée : $e');
    }
  }

  Widget field(
    TextEditingController c,
    String label,
    String hint, {
    int lines = 3,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: TextField(
      controller: c,
      minLines: lines,
      maxLines: lines + 5,
      decoration: InputDecoration(
        labelText: label.tr(context),
        hintText: hint.tr(context),
        alignLabelWithHint: true,
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BrandMark(),
                    const SizedBox(width: 12),
                    Text(
                      'Prinxora',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    const ProfilesButton(),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Local · sans compte'.tr(context),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const LanguagePanel(),
                const SizedBox(height: 24),
                LinearProgressIndicator(value: (step + 1) / 3, minHeight: 3),
                const SizedBox(height: 28),
                PageHeading(
                  switch (step) {
                    0 => 'Un espace qui part de vous.',
                    1 => 'Transformons vos idées en actions.',
                    _ => 'Vérifiez votre point de départ.',
                  },
                  switch (step) {
                    0 => 'Quelques réponses suffisent. Tout est facultatif et reste sur cet appareil.',
                    1 => 'Un élément par ligne. Aucune date ne sera inventée.',
                    _ => 'Rien n’est créé avant votre validation. Revenez en arrière pour corriger.',
                  },
                ),
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (step == 0) ...[
                        field(
                          name,
                          'Comment vous appeler ?',
                          'Votre prénom ou votre pseudonyme',
                          lines: 1,
                        ),
                        field(
                          contextText,
                          'Votre situation, vos ambitions et vos disponibilités',
                          'Décrivez librement votre recherche, votre travail, vos habitudes et les contraintes de votre semaine…',
                          lines: 7,
                        ),
                        const Text(
                          'Ce texte sera conservé dans une note. Cette version ne prétend pas interpréter automatiquement votre récit avec une IA.',
                        ),
                      ],
                      if (step == 1) ...[
                        field(
                          goals,
                          'Quels résultats souhaitez-vous atteindre ?',
                          'Un objectif par ligne',
                        ),
                        field(
                          projects,
                          'Quels projets occupent votre attention ?',
                          'Un projet par ligne',
                        ),
                        field(
                          tasks,
                          'Quelles sont les prochaines actions concrètes ?',
                          'Une tâche par ligne',
                        ),
                        const Text(
                          'S’il y a un seul objectif, les nouveaux projets lui seront reliés. S’il y a un seul projet, les nouvelles tâches lui seront reliées. Sinon, vous choisirez les liens vous-même.',
                        ),
                      ],
                      if (step == 2) ...[
                        if (proposal.isEmpty)
                          const Text(
                            'Votre espace sera vide et prêt à être personnalisé.',
                          ),
                        ...proposal.map(
                          (item) => ListTile(
                            leading: Icon(kindIcon(item.kind)),
                            title: Text(item.title),
                            subtitle: Text(
                              [
                                item.kind.label.tr(context),
                                if (item.projectId != null) 'Projet lié',
                                if (item.goalId != null) 'Objectif lié',
                              ].join(' · '),
                            ),
                          ),
                        ),
                      ],
                      if (error != null)
                        Text(
                          error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.icon(
                      onPressed: () {
                        if (step == 2) {
                          finish();
                          return;
                        }
                        final next = step + 1;
                        setState(() {
                          error = null;
                          if (next == 2) {
                            proposal = buildProposal(
                              goals: goals.text,
                              projects: projects.text,
                              tasks: tasks.text,
                              context: contextText.text,
                            );
                          }
                          step = next;
                        });
                      },
                      icon: Icon(step == 2 ? Icons.check : Icons.arrow_forward),
                      label: Text(
                        (step == 2 ? 'Créer mon espace' : 'Continuer').tr(
                          context,
                        ),
                      ),
                    ),
                    if (step > 0)
                      OutlinedButton(
                        onPressed: () => setState(() => step--),
                        child: Text('Retour'.tr(context)),
                      ),
                    TextButton(
                      onPressed: widget.reconfigure
                          ? widget.onFinished
                          : () => finish(skip: true),
                      child: Text(
                        (widget.reconfigure
                                ? 'Annuler'
                                : 'Configurer plus tard')
                            .tr(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Aucune transmission externe. Vous gardez le contrôle de vos données.',
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
