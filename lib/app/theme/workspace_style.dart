import 'package:material_ui/material_ui.dart';

class WorkspaceStyle extends ThemeExtension<WorkspaceStyle> {
  const WorkspaceStyle(this.radius);
  final double radius;
  @override
  WorkspaceStyle copyWith({double? radius}) =>
      WorkspaceStyle(radius ?? this.radius);
  @override
  WorkspaceStyle lerp(covariant WorkspaceStyle? other, double t) =>
      other == null
      ? this
      : WorkspaceStyle(radius + (other.radius - radius) * t);
}
