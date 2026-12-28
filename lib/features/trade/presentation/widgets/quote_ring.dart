import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';

class QuoteRing extends StatelessWidget {
  const QuoteRing({required this.quoteId, super.key});

  final int quoteId;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(quoteId),
      tween: Tween(begin: 1, end: 0),
      duration: AppDurations.quote,
      builder: (context, remaining, _) => CustomPaint(
        size: Size.square(16.w),
        painter: _RingPainter(remaining),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.remaining);

  final double remaining;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1.5);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawOval(rect, stroke..color = AppColors.track)
      ..drawArc(
        rect,
        -pi / 2,
        -2 * pi * remaining,
        false,
        stroke..color = AppColors.flood,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.remaining != remaining;
}
