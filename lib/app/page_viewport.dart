import 'package:material_ui/material_ui.dart';

/// A leaf route scrolls, never the Navigator hosted by ShellRoute.
class PageViewport extends StatelessWidget {
  const PageViewport({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width >= 1050 ? 34 : 18),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1500),
        child: child,
      ),
    ),
  );
}
