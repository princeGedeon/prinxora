import 'package:material_ui/material_ui.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36});
  final double size;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * .25),
    child: Image.asset(
      'assets/brand/prinxora.png',
      width: size,
      height: size,
      semanticLabel: 'Logo Prinxora',
      filterQuality: FilterQuality.high,
    ),
  );
}
