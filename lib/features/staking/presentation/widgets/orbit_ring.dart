import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/shared/global_widgets/coin_glyph.dart';

class OrbitRing extends StatefulWidget {
  const OrbitRing({
    required this.coinId,
    required this.share,
    required this.isActive,
    super.key,
  });

  final String coinId;
  final double share;
  final bool isActive;

  @override
  State<OrbitRing> createState() => _OrbitRingState();
}

class _OrbitRingState extends State<OrbitRing>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppDurations.orbit,
  );

  @override
  void initState() {
    super.initState();
    if (widget.isActive) _controller.repeat();
  }

  @override
  void didUpdateWidget(OrbitRing old) {
    super.didUpdateWidget(old);
    if (old.isActive == widget.isActive) return;
    widget.isActive ? _controller.repeat() : _controller.stop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: widget.isActive ? 1 : 0),
      duration: AppDurations.slow,
      builder: (context, energy, child) => CustomPaint(
        size: Size.square(220.w),
        painter: _OrbitPainter(
          turn: _controller,
          energy: energy,
          share: widget.share,
        ),
        child: child,
      ),
      child: SizedBox.square(
        dimension: 220.w,
        child: Center(child: CoinGlyph(coinId: widget.coinId, size: 56)),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({
    required this.turn,
    required this.energy,
    required this.share,
  }) : super(repaint: turn);

  final Animation<double> turn;
  final double energy;
  final double share;

  static const _orbits = [(0.62, 1, 0.0), (0.80, 2, 0.35), (0.98, 1, 0.7)];
  static const _trail = 28;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final reach = size.width / 2 - 6;
    for (final (scale, laps, offset) in _orbits) {
      final radius = reach * scale;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = AppColors.track,
      );
      final head = (turn.value * laps + offset) * 2 * pi;
      for (var i = _trail; i >= 0; i--) {
        final angle = head - i * 0.035;
        final fade = 1 - i / _trail;
        canvas.drawCircle(
          center + Offset(cos(angle), sin(angle)) * radius,
          i == 0 ? 5 : 2.2 * fade,
          Paint()
            ..color = AppColors.flood.withValues(
              alpha: i == 0 ? 0.35 + energy * 0.65 : fade * 0.6 * energy,
            ),
        );
      }
    }
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: reach * 0.44),
      -pi / 2,
      2 * pi * share,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = AppColors.flood,
    );
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.energy != energy || old.share != share;
}
