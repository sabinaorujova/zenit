import 'package:flutter/material.dart';
import 'package:zenit/core/theme/app_spacing.dart';

class Reveal extends StatelessWidget {
  const Reveal({required this.order, required this.child, super.key});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final wait = AppDurations.stagger * order;
    final total = wait + AppDurations.medium;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(
        wait.inMilliseconds / total.inMilliseconds,
        1,
        curve: Curves.easeOutCubic,
      ),
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, AppSpacing.xl * (1 - value)),
          child: child,
        ),
      ),
    );
  }
}
