import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/widgets/async_action.dart';
import '../../../core/widgets/components.dart';
import '../../workspace/views/workspace_widgets.dart';
import '../controllers/notification_controller.dart';

class NotificationsPanel extends ConsumerStatefulWidget {
  const NotificationsPanel({super.key});
  @override
  ConsumerState<NotificationsPanel> createState() => _NotificationsPanelState();
}

class _NotificationsPanelState extends ConsumerState<NotificationsPanel> {
  bool working = false;
  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(notificationSettingsProvider);
    final controller = ref.read(notificationControllerProvider);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Notifications système'.tr(context),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Activer les notifications'.tr(context)),
            value: settings.enabled,
            onChanged: working
                ? null
                : (value) async {
                    setState(() => working = true);
                    await runAction(context, () async {
                      await controller.setEnabled(value);
                      return null;
                    });
                    if (mounted) {
                      setState(() => working = false);
                    }
                  },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Fin des phases Pomodoro'.tr(context)),
            value: settings.pomodoro,
            onChanged: !settings.enabled
                ? null
                : (v) => perform(
                    context,
                    () => controller.setCategory('pomodoro', v),
                  ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Échéances des tâches'.tr(context)),
            value: settings.deadlines,
            onChanged: !settings.enabled
                ? null
                : (v) => perform(
                    context,
                    () => controller.setCategory('deadlines', v),
                  ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Afficher les titres des tâches'.tr(context)),
            value: settings.showTitles,
            onChanged: !settings.enabled
                ? null
                : (v) => perform(
                    context,
                    () => controller.setCategory('showTitles', v!),
                  ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: !settings.enabled
                  ? null
                  : () => runAction(context, () async {
                      await controller.test();
                      return 'Notification demandée au système. Vérifiez aussi son mode Ne pas déranger.';
                    }),
              icon: const Icon(Icons.notifications_active_outlined),
              label: Text('Tester une notification'.tr(context)),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Prinxora doit rester ouverte, même réduite. Les échéances sont vérifiées toutes les 30 secondes et signalées une seule fois dans les cinq minutes précédentes. Pas d’accumulation de rappels anciens. Le système peut masquer les bannières en mode Ne pas déranger. Les sons du Pomodoro se règlent séparément.'
                .tr(context),
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
