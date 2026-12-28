import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({this.width, this.height, this.radius, super.key});

  const SkeletonBox.circle(double size, {super.key})
    : width = size,
      height = size,
      radius = size;

  final double? width;
  final double? height;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceActive,
        borderRadius: BorderRadius.circular(radius ?? AppRadius.pill),
      ),
    );
  }
}

class SkeletonText extends StatelessWidget {
  const SkeletonText(this.style, {required this.width, super.key});

  static const _inkShare = 0.62;

  final TextStyle style;
  final double width;

  @override
  Widget build(BuildContext context) {
    final line = style.fontSize! * style.height!;
    return SizedBox(
      width: width.w,
      height: line,
      child: Center(
        child: SkeletonBox(
          width: width.w,
          height: line * _inkShare,
          radius: 8.r,
        ),
      ),
    );
  }
}

class SkeletonRow extends StatelessWidget {
  const SkeletonRow(
    this.style, {
    required this.start,
    required this.end,
    super.key,
  });

  final TextStyle style;
  final double start;
  final double end;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SkeletonText(style, width: start),
        SkeletonText(style, width: end),
      ],
    );
  }
}

class SkeletonChart extends StatelessWidget {
  const SkeletonChart({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(size: Size.infinite, painter: _WavePainter());
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter();

  static const _steps = 60;

  @override
  void paint(Canvas canvas, Size size) {
    final wave = Path();
    for (var i = 0; i <= _steps; i++) {
      final ratio = i / _steps;
      final level =
          0.5 -
          ratio * 0.16 +
          sin(ratio * 9) * 0.09 +
          sin(ratio * 21 + 1) * 0.04;
      final point = Offset(ratio * size.width, level * size.height);
      i == 0
          ? wave.moveTo(point.dx, point.dy)
          : wave.lineTo(point.dx, point.dy);
    }
    final area = Path.from(wave)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.surfaceActive.withValues(alpha: 0.7),
              AppColors.surfaceActive.withValues(alpha: 0),
            ],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        wave,
        Paint()
          ..color = AppColors.track
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_WavePainter old) => false;
}
