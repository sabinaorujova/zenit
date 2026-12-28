import 'package:flutter/material.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';

class ExpandRoute<T> extends MaterialPageRoute<T> {
  ExpandRoute({required this.origin, required super.builder});

  final Rect origin;

  static Widget? _holdStill(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    bool allowSnapshotting,
    Widget? child,
  ) => child;

  @override
  Duration get transitionDuration => AppDurations.expand;

  @override
  Duration get reverseTransitionDuration => AppDurations.collapse;

  @override
  DelegatedTransitionBuilder? get delegatedTransition => _holdStill;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final isSwiping = popGestureInProgress;
    return _Expansion(
      animation: isSwiping ? kAlwaysCompleteAnimation : animation,
      origin: origin,
      child: super.buildTransitions(
        context,
        isSwiping ? animation : kAlwaysCompleteAnimation,
        secondaryAnimation,
        child,
      ),
    );
  }
}

class _Expansion extends StatefulWidget {
  const _Expansion({
    required this.animation,
    required this.origin,
    required this.child,
  });

  final Animation<double> animation;
  final Rect origin;
  final Widget child;

  @override
  State<_Expansion> createState() => _ExpansionState();
}

class _ExpansionState extends State<_Expansion> {
  static const _content = Interval(0.2, 0.6, curve: Curves.easeOut);
  static const _surface = Interval(0, 0.06);

  late CurvedAnimation _growth = _curved();

  CurvedAnimation _curved() => CurvedAnimation(
    parent: widget.animation,
    curve: const Cubic(0.2, 0.8, 0.2, 1),
    reverseCurve: Curves.easeInOutCubic,
  );

  @override
  void didUpdateWidget(_Expansion old) {
    super.didUpdateWidget(old);
    if (old.animation == widget.animation) return;
    _growth.dispose();
    _growth = _curved();
  }

  @override
  void dispose() {
    _growth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    final start = MediaQuery.disableAnimationsOf(context)
        ? screen
        : widget.origin;
    return AnimatedBuilder(
      animation: _growth,
      child: widget.child,
      builder: (context, child) {
        final value = widget.animation.value;
        final rect = Rect.lerp(start, screen, _growth.value)!;
        final isOpen = value == 1;
        return ClipRRect(
          clipBehavior: isOpen ? Clip.none : Clip.antiAlias,
          clipper: _RectClipper(rect, AppRadius.panel * (1 - _growth.value)),
          child: ColoredBox(
            color: AppColors.surface.withValues(
              alpha: isOpen ? 0 : _surface.transform(value),
            ),
            child: Opacity(
              opacity: _content.transform(value),
              child: Transform.translate(
                offset: Offset(0, rect.top),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RectClipper extends CustomClipper<RRect> {
  const _RectClipper(this.rect, this.radius);

  final Rect rect;
  final double radius;

  @override
  RRect getClip(Size size) =>
      RRect.fromRectAndRadius(rect, Radius.circular(radius));

  @override
  bool shouldReclip(_RectClipper old) =>
      old.rect != rect || old.radius != radius;
}
