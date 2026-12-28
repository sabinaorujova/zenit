import 'package:flutter/material.dart';
import 'package:zenit/core/theme/app_colors.dart';

class SurfaceBox extends StatelessWidget {
  const SurfaceBox({
    required this.radius,
    required this.child,
    this.isActive = false,
    super.key,
  });

  final double radius;
  final bool isActive;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: shape,
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: ColoredBox(
          color: isActive ? AppColors.surfaceActive : AppColors.surface,
          child: child,
        ),
      ),
    );
  }
}
