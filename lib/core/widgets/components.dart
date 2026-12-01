import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../features/workspace/models/workspace_item.dart';
import '../l10n/app_strings.dart';
import '../../app/theme/workspace_style.dart';

const accent = Color(0xFFB4A3FF);
const mint = Color(0xFF6ACCB2);

IconData kindIcon(ItemKind kind) => switch (kind) {
  ItemKind.goal => Icons.flag_outlined,
  ItemKind.project => Icons.folder_outlined,
  ItemKind.task => Icons.check_circle_outline,
  ItemKind.note => Icons.description_outlined,
  ItemKind.routine => Icons.repeat_rounded,
  ItemKind.event => Icons.event_outlined,
};
String dateLabel(DateTime? date) => date == null
    ? AppStrings(Locale(Intl.getCurrentLocale().split('_').first))
          .text('Sans date')
    : DateFormat.yMMMd().format(date);
String timeLabel(DateTime date) => DateFormat.Hm().format(date);

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(
        Theme.of(context).extension<WorkspaceStyle>()?.radius ?? 16,
      ),
      side: BorderSide(
        color: Theme.of(context).dividerColor.withValues(alpha: .12),
      ),
    ),
    child: Padding(padding: padding, child: child),
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, this.subtitle, {super.key, this.action});
  final String title, subtitle;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 28),
    child: LayoutBuilder(
      builder: (context, constraints) => Wrap(
        spacing: 20,
        runSpacing: 16,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: constraints.maxWidth > 700
                ? constraints.maxWidth - 220
                : constraints.maxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.tr(context),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle.tr(context),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          ?action,
        ],
      ),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.onAdd,
    this.label = 'Créer un élément',
  });
  final String title, message, label;
  final VoidCallback? onAdd;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 12),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_awesome_mosaic_outlined,
              size: 38,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 18),
            Text(
              title.tr(context),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(message.tr(context), textAlign: TextAlign.center),
            if (onAdd != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: Text(label.tr(context)),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class ItemTile extends StatelessWidget {
  const ItemTile({
    super.key,
    required this.item,
    required this.onOpen,
    this.onToggle,
    this.contextLabel,
  });
  final WorkspaceItem item;
  final VoidCallback onOpen;
  final VoidCallback? onToggle;
  final String? contextLabel;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    leading: onToggle == null
        ? Icon(
            kindIcon(item.kind),
            color: Theme.of(context).colorScheme.primary,
          )
        : Checkbox(value: item.done, onChanged: (_) => onToggle!()),
    title: Text(
      item.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        decoration: item.done ? TextDecoration.lineThrough : null,
        color: item.done
            ? Theme.of(context).colorScheme.onSurfaceVariant
            : null,
      ),
    ),
    subtitle: Text(
      [
        ?contextLabel,
        if (item.due != null) dateLabel(item.due),
        if (item.kind == ItemKind.task) '${item.minutes} min',
      ].join(' · '),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: item.priority == 2
        ? Tooltip(
            message: 'Priorité haute'.tr(context),
            child: const Icon(
              Icons.flag_rounded,
              color: Color(0xFFE7AB82),
              size: 18,
            ),
          )
        : null,
    onTap: onOpen,
  );
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String message, {
  String label = 'Confirmer',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title.tr(context)),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(message.tr(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler'.tr(context)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(label.tr(context)),
          ),
        ],
      ),
    ) ??
    false;

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
