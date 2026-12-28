import 'package:flutter/material.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/shared/global_widgets/shimmer.dart';

class LoadingSwitch extends StatelessWidget {
  const LoadingSwitch({
    required this.isLoading,
    required this.skeleton,
    required this.builder,
    super.key,
  });

  final bool isLoading;
  final Widget skeleton;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppDurations.medium,
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.passthrough, children: [...previous, ?current]),
      child: isLoading
          ? Shimmer(key: const ValueKey(true), child: skeleton)
          : KeyedSubtree(key: const ValueKey(false), child: builder(context)),
    );
  }
}
