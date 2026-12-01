import 'package:material_ui/material_ui.dart';

import 'components.dart';

Future<void> runAction(
  BuildContext context,
  Future<String?> Function() operation,
) async {
  try {
    final message = await operation();
    if (context.mounted && message != null) {
      showMessage(context, message);
    }
  } catch (e) {
    if (context.mounted) {
      showMessage(context, 'Opération non terminée : $e');
    }
  }
}
