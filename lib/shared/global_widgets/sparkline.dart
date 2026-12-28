import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Sparkline extends StatelessWidget {
  const Sparkline({required this.points, required this.color, super.key});

  final List<double> points;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(56.w, 28.h),
      painter: _SparklinePainter(points: points, color: color),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.points, required this.color});

  final List<double> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final low = points.reduce((a, b) => a < b ? a : b);
    final high = points.reduce((a, b) => a > b ? a : b);
    final span = high == low ? 1 : high - low;
    Offset point(int i) => Offset(
      i / (points.length - 1) * size.width,
      (1 - (points[i] - low) / span) * size.height,
    );

    final line = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < points.length; i++) {
      line.lineTo(point(i).dx, point(i).dy);
    }
    canvas
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..shader = LinearGradient(
            colors: [color.withValues(alpha: 0.2), color],
          ).createShader(Offset.zero & size),
      )
      ..drawCircle(point(points.length - 1), 2.6, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.points != points || old.color != color;
}
