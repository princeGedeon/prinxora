import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_action.dart';
import '../../../core/widgets/components.dart';
import '../../../core/l10n/app_strings.dart';
import '../../workspace/views/workspace_widgets.dart';
import '../controllers/sound_controller.dart';
import '../models/sound_settings.dart';

class SoundsPanel extends ConsumerStatefulWidget {
  const SoundsPanel({super.key});
  @override
  ConsumerState<SoundsPanel> createState() => _SoundsPanelState();
}

class _SoundsPanelState extends ConsumerState<SoundsPanel> {
  double? draftVolume;
  bool testing = false;
  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(soundSettingsProvider);
    final controller = ref.read(soundControllerProvider);
    final volume = draftVolume ?? settings.volume;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Sons du Pomodoro'.tr(context),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Une sonnerie distincte après le travail, la pause courte et la pause longue. Aucun son à chaque clic.',
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Activer les sons de fin de phase'.tr(context)),
            subtitle: Text(
              settings.enabled
                  ? 'Sons autorisés pour ce profil'.tr(context)
                  : 'Mode silencieux'.tr(context),
            ),
            value: settings.enabled,
            onChanged: (v) => perform(context, () => controller.setEnabled(v)),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey(settings.style),
            initialValue: settings.style,
            isExpanded: true,
            decoration: InputDecoration(labelText: 'Sonnerie'.tr(context)),
            items: soundStyles.entries
                .map(
                  (s) => DropdownMenuItem(
                    value: s.key,
                    child: Text(s.value.tr(context)),
                  ),
                )
                .toList(),
            onChanged: (v) => perform(context, () => controller.setStyle(v!)),
          ),
          const SizedBox(height: 14),
          Text('Volume : ${(volume * 100).round()} %'),
          Slider(
            value: volume,
            divisions: 20,
            label: '${(volume * 100).round()} %',
            onChanged: settings.enabled
                ? (v) => setState(() => draftVolume = v)
                : null,
            onChangeEnd: settings.enabled
                ? (v) {
                    perform(context, () => controller.setVolume(v));
                    setState(() => draftVolume = null);
                  }
                : null,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: !settings.enabled || settings.volume == 0 || testing
                  ? null
                  : () async {
                      setState(() => testing = true);
                      await runAction(context, () async {
                        await controller.play(FocusCue.work);
                        return 'Son de test envoyé au périphérique audio. Vérifiez aussi le volume du système.';
                      });
                      if (mounted) {
                        setState(() => testing = false);
                      }
                    },
              icon: const Icon(Icons.volume_up_outlined),
              label: Text((testing ? 'Lecture…' : 'Tester le son').tr(context)),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Sous Windows, les sons fonctionnent tant que Prinxora est ouverte, même réduite. Sur mobile, le système peut suspendre l’application en arrière-plan. Les alertes application fermée restent à ajouter. Les notifications visuelles se règlent dans la section suivante. Le volume et le mode silencieux de votre appareil s’appliquent aussi.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
