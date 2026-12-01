import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import '../../../core/l10n/app_strings.dart';
import '../../workspace/controllers/workspace_controller.dart';
import '../../workspace/models/workspace_item.dart';
import '../../workspace/views/workspace_widgets.dart';
import '../controllers/focus_controller.dart';

class FocusScreen extends ConsumerWidget {
  const FocusScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(focusControllerProvider);
    final controller = ref.read(focusControllerProvider.notifier);
    final items = ref.watch(workspaceControllerProvider).items;
    final tasks = items
        .where(
          (t) =>
              t.kind == ItemKind.task &&
              t.status != 'archived' &&
              (!t.done || t.id == state.task),
        )
        .toList();
    final selected = tasks.any((t) => t.id == state.task) ? state.task : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          'Une chose à la fois.',
          'Concentrez-vous, puis soufflez. Le suivi du temps reste un choix.',
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Panel(
              child: Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'work',
                          label: Text('Concentration'.tr(context)),
                        ),
                        ButtonSegment(
                          value: 'short',
                          label: Text('Pause courte'.tr(context)),
                        ),
                        ButtonSegment(
                          value: 'long',
                          label: Text('Pause longue'.tr(context)),
                        ),
                      ],
                      selected: {state.phase},
                      onSelectionChanged: state.running
                          ? null
                          : (v) => perform(
                              context,
                              () => controller.selectPhase(v.first),
                            ),
                    ),
                  ),
                  const SizedBox(height: 38),
                  SizedBox(
                    width: 235,
                    height: 235,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: (1 - state.remaining / state.duration).clamp(
                              0,
                              1,
                            ),
                            strokeWidth: 5,
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .surfaceContainer,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${(state.remaining ~/ 60).toString().padLeft(2, '0')}:${(state.remaining % 60).toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontSize: 49,
                                fontWeight: FontWeight.w300,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              state.running
                                  ? 'Votre temps est protégé.'.tr(context)
                                  : 'Prêt quand vous l’êtes.'.tr(context),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () => perform(
                          context,
                          state.running ? controller.pause : controller.start,
                        ),
                        icon: Icon(
                          state.running ? Icons.pause : Icons.play_arrow,
                        ),
                        label: Text(
                          (state.running ? 'Pause' : 'Démarrer').tr(context),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => perform(context, controller.reset),
                        icon: const Icon(Icons.restart_alt),
                        label: Text('Réinitialiser'.tr(context)),
                      ),
                      TextButton(
                        onPressed: state.running
                            ? null
                            : () => showDialog<void>(
                                context: context,
                                builder: (_) =>
                                    const FocusConfigurationDialog(),
                              ),
                        child: Text('Durées et cycles'.tr(context)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  DropdownButtonFormField<String>(
                    key: ValueKey(selected),
                    initialValue: selected,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Tâche de cette session (facultatif)'.tr(
                        context,
                      ),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text('Concentration libre'.tr(context)),
                      ),
                      ...tasks.map(
                        (t) => DropdownMenuItem(
                          value: t.id,
                          child: Text(t.title, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                    onChanged: state.running
                        ? null
                        : (v) => perform(
                            context,
                            () => controller.selectTask(v == '' ? null : v),
                          ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '${state.completed} session(s) terminée(s) · ${state.focusSeconds ~/ 60} minutes cumulées',
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Chaque phase suivante attend votre démarrage. Heure de fin persistée pour résister aux interruptions. Pas encore d’alerte système lorsque l’application est fermée.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                  if (state.error != null)
                    Text(
                      state.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class FocusConfigurationDialog extends ConsumerStatefulWidget {
  const FocusConfigurationDialog({super.key});
  @override
  ConsumerState<FocusConfigurationDialog> createState() =>
      _FocusConfigurationDialogState();
}

class _FocusConfigurationDialogState
    extends ConsumerState<FocusConfigurationDialog> {
  final form = GlobalKey<FormState>();
  late final List<TextEditingController> controls;
  @override
  void initState() {
    super.initState();
    final s = ref.read(focusControllerProvider);
    controls = [
      s.work,
      s.short,
      s.long,
      s.cycles,
    ].map((v) => TextEditingController(text: '$v')).toList();
  }

  @override
  void dispose() {
    for (final c in controls) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Votre rythme'.tr(context)),
    content: SizedBox(
      width: 380,
      child: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < controls.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: TextFormField(
                    controller: controls[i],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: [
                        'Travail (min)',
                        'Pause courte (min)',
                        'Pause longue (min)',
                        'Cycles avant pause longue',
                      ][i].tr(context),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      return n == null || n < 1 || n > [180, 60, 120, 12][i]
                          ? 'Valeur de 1 à ${[180, 60, 120, 12][i]}.'
                          : null;
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text('Annuler'.tr(context)),
      ),
      FilledButton(
        onPressed: () {
          if (!form.currentState!.validate()) {
            return;
          }
          final n = controls.map((c) => int.parse(c.text)).toList();
          perform(context, () {
            ref
                .read(focusControllerProvider.notifier)
                .configure(n[0], n[1], n[2], n[3]);
            Navigator.pop(context);
          });
        },
        child: Text('Enregistrer'.tr(context)),
      ),
    ],
  );
}
