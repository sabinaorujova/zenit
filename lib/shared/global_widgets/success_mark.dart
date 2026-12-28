import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';

class SuccessMark extends StatefulWidget {
  const SuccessMark({required this.title, required this.subtitle, super.key});

  final String title;
  final String subtitle;

  @override
  State<SuccessMark> createState() => _SuccessMarkState();
}

class _SuccessMarkState extends State<SuccessMark>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
  )..forward();
  late final _flood = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutCubic,
  );
  late final _text = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.5, 1, curve: Curves.easeOutCubic),
  );

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _flood.dispose();
    _text.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flood,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: ClipPath(clipper: _FloodClipper(_flood.value), child: child),
      ),
      child: ColoredBox(
        color: AppColors.flood,
        child: SizedBox.expand(
          child: FadeTransition(
            opacity: _text,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(_text),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.subtitle,
                    style: AppTypography.title.copyWith(color: AppColors.bg),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    widget.title,
                    style: AppTypography.action.copyWith(color: AppColors.bg),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloodClipper extends CustomClipper<Path> {
  const _FloodClipper(this.progress);

  final double progress;

  @override
  Path getClip(Size size) {
    final origin = Offset(size.width / 2, 0);
    final reach = Offset(size.width / 2, size.height).distance * 1.05;
    return Path()
      ..addOval(Rect.fromCircle(center: origin, radius: reach * progress));
  }

  @override
  bool shouldReclip(_FloodClipper old) => old.progress != progress;
}
