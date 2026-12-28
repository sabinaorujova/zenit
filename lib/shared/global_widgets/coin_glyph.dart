import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_colors.dart';

class CoinGlyph extends StatelessWidget {
  const CoinGlyph({
    required this.coinId,
    this.size = 24,
    this.color = AppColors.ink,
    super.key,
  });

  final String coinId;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size.w),
      painter: _GlyphPainter(coinId, color),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.coinId, this.color);

  final String coinId;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    switch (coinId) {
      case 'btc':
        canvas.drawPath(_bitcoin, stroke);
      case 'eth':
        canvas.drawPath(_ethereum, fill);
      case 'sol':
        canvas.drawPath(_solana, fill);
      case 'gram':
        canvas.drawPath(_gram, stroke);
      default:
        canvas.drawPath(_ripple, stroke);
    }
  }

  static final _bitcoin = Path()
    ..moveTo(8, 5)
    ..lineTo(13.2, 5)
    ..cubicTo(17.6, 5, 17.6, 11.8, 13.2, 11.8)
    ..lineTo(8, 11.8)
    ..moveTo(13.2, 11.8)
    ..cubicTo(18.8, 11.8, 18.8, 19, 13.2, 19)
    ..lineTo(8, 19)
    ..moveTo(8, 5)
    ..lineTo(8, 19)
    ..moveTo(10.2, 2)
    ..lineTo(10.2, 5)
    ..moveTo(13.6, 2)
    ..lineTo(13.6, 5)
    ..moveTo(10.2, 19)
    ..lineTo(10.2, 22)
    ..moveTo(13.6, 19)
    ..lineTo(13.6, 22);

  static final _ethereum = Path()
    ..addPolygon(const [
      Offset(12, 1.5),
      Offset(18.6, 12.2),
      Offset(12, 16),
      Offset(5.4, 12.2),
    ], true)
    ..addPolygon(const [
      Offset(5.4, 14.6),
      Offset(12, 18.4),
      Offset(18.6, 14.6),
      Offset(12, 22.5),
    ], true);

  static final _solana = Path()
    ..addPolygon(const [
      Offset(7, 4),
      Offset(21, 4),
      Offset(17.5, 7.6),
      Offset(3.5, 7.6),
    ], true)
    ..addPolygon(const [
      Offset(3.5, 10.2),
      Offset(17.5, 10.2),
      Offset(21, 13.8),
      Offset(7, 13.8),
    ], true)
    ..addPolygon(const [
      Offset(7, 16.4),
      Offset(21, 16.4),
      Offset(17.5, 20),
      Offset(3.5, 20),
    ], true);

  static final _gram = Path()
    ..addPolygon(const [Offset(3.8, 5), Offset(20.2, 5), Offset(12, 20)], true)
    ..moveTo(12, 5)
    ..lineTo(12, 20);

  static final _ripple = Path()
    ..moveTo(4, 5)
    ..cubicTo(9, 11.4, 15, 11.4, 20, 5)
    ..moveTo(4, 19)
    ..cubicTo(9, 12.6, 15, 12.6, 20, 19);

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.coinId != coinId || old.color != color;
}
