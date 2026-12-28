import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';

class LineChart extends StatelessWidget {
  const LineChart({
    required this.points,
    this.reference,
    this.marks = const [],
    this.fall,
    this.selected,
    this.onScrub,
    this.tooltip,
    this.levelLabel,
    super.key,
  });

  static const inset = 24.0;
  static const _samples = 145;

  final List<double> points;
  final List<double>? reference;
  final List<int> marks;
  final (int, int)? fall;
  final int? selected;
  final ValueChanged<int?>? onScrub;
  final String Function(double progress)? tooltip;
  final String Function(double value)? levelLabel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        void scrub(Offset position) {
          if (points.length < 2) return;
          final ratio = (position.dx / constraints.maxWidth).clamp(0.0, 1.0);
          final index = (ratio * (points.length - 1)).round();
          if (index == selected) return;
          HapticFeedback.selectionClick();
          onScrub?.call(index);
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: onScrub == null
              ? null
              : (details) => scrub(details.localPosition),
          onHorizontalDragUpdate: onScrub == null
              ? null
              : (details) => scrub(details.localPosition),
          onHorizontalDragEnd: onScrub == null ? null : (_) => onScrub!(null),
          onHorizontalDragCancel: onScrub == null ? null : () => onScrub!(null),
          child: TweenAnimationBuilder<List<double>>(
            tween: _ShapeTween(end: _normalized(points, reference ?? points)),
            duration: AppDurations.medium,
            curve: Curves.easeInOutCubic,
            builder: (context, shape, _) => CustomPaint(
              size: Size.infinite,
              painter: _ChartPainter(
                shape: shape.sublist(0, _samples),
                reference: reference == null ? null : shape.sublist(_samples),
                marks: [for (final mark in marks) _sample(mark)],
                fall: fall == null
                    ? null
                    : (_sample(fall!.$1), _sample(fall!.$2)),
                selected: selected == null ? null : _sample(selected!),
                tooltip: _tooltipText,
                levels: _levels,
              ),
            ),
          ),
        );
      },
    );
  }

  int _sample(int index) => points.length < 2
      ? 0
      : (index / (points.length - 1) * (_samples - 1)).round();

  String? get _tooltipText {
    final index = selected;
    if (index == null || index >= points.length) return null;
    return tooltip?.call(index / (points.length - 1));
  }

  (String, String)? get _levels {
    final label = levelLabel;
    if (label == null || points.length < 2) return null;
    return (label(points.reduce(min)), label(points.reduce(max)));
  }

  static List<double> _normalized(List<double> values, List<double> reference) {
    if (values.length < 2) return List.filled(_samples * 2, 0.5);
    final low = [...values, ...reference].reduce((a, b) => a < b ? a : b);
    final high = [...values, ...reference].reduce((a, b) => a > b ? a : b);
    final span = high == low ? 1.0 : high - low;
    return [
      ..._resampled(values, low, span),
      ..._resampled(reference, low, span),
    ];
  }

  static List<double> _resampled(List<double> values, double low, double span) {
    return List.generate(_samples, (i) {
      final position = i / (_samples - 1) * (values.length - 1);
      final index = position.floor().clamp(0, values.length - 2);
      final value =
          values[index] +
          (values[index + 1] - values[index]) * (position - index);
      return (value - low) / span;
    });
  }
}

class _ShapeTween extends Tween<List<double>> {
  _ShapeTween({super.end});

  @override
  List<double> lerp(double t) =>
      List.generate(end!.length, (i) => begin![i] + (end![i] - begin![i]) * t);
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter({
    required this.shape,
    required this.reference,
    required this.marks,
    required this.fall,
    required this.selected,
    required this.tooltip,
    required this.levels,
  });

  final List<double> shape;
  final List<double>? reference;
  final List<int> marks;
  final (int, int)? fall;
  final int? selected;
  final String? tooltip;
  final (String, String)? levels;

  static const _edge = 14.0;
  static const _columns = 12;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = LineChart.inset;
    Offset place(int i, double level) => Offset(
      i / (shape.length - 1) * (size.width - _edge),
      inset + (1 - level) * (size.height - inset * 2),
    );
    Offset point(int i) => place(i, shape[i]);
    Path trace(List<double> levels, int from, int to) {
      final path = Path()
        ..moveTo(place(from, levels[from]).dx, place(from, levels[from]).dy);
      for (var i = from + 1; i <= to; i++) {
        path.lineTo(place(i, levels[i]).dx, place(i, levels[i]).dy);
      }
      return path;
    }

    _paintColumns(canvas, size, point);
    final opening = point(0).dy;
    for (var x = 0.0; reference == null && x < size.width; x += 9) {
      canvas.drawLine(
        Offset(x, opening),
        Offset(x + 3, opening),
        Paint()..color = AppColors.track,
      );
    }
    final line = trace(shape, 0, shape.length - 1);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (reference case final levels?) {
      canvas.drawPath(
        trace(levels, 0, levels.length - 1),
        stroke..color = AppColors.accent,
      );
    }
    final marker = point(
      (selected ?? shape.length - 1).clamp(0, shape.length - 1),
    );
    canvas
      ..drawPath(line, stroke..color = AppColors.track)
      ..save()
      ..clipRect(Rect.fromLTRB(-4, 0, marker.dx, size.height))
      ..drawPath(line, stroke..color = AppColors.ink);
    if (fall case (final peak, final trough) when trough > peak) {
      canvas.drawPath(
        trace(shape, peak, trough),
        stroke..color = AppColors.loss,
      );
    }
    for (final mark in marks) {
      canvas
        ..drawCircle(point(mark), 5, Paint()..color = AppColors.bg)
        ..drawCircle(point(mark), 3, Paint()..color = AppColors.flood);
    }
    canvas
      ..restore()
      ..drawCircle(
        marker,
        14,
        Paint()..color = AppColors.light.withValues(alpha: 0.25),
      )
      ..drawCircle(marker, 6, Paint()..color = AppColors.ink);
    if (levels case (final low, final high) when selected == null) {
      _paintLevel(
        canvas,
        size,
        point(shape.indexOf(shape.reduce(min))),
        low,
        isAbove: false,
      );
      _paintLevel(
        canvas,
        size,
        point(shape.indexOf(shape.reduce(max))),
        high,
        isAbove: true,
      );
    }
    if (tooltip != null) _paintTooltip(canvas, size, marker, tooltip!);
  }

  void _paintColumns(Canvas canvas, Size size, Offset Function(int) point) {
    final step = (shape.length - 1) ~/ _columns;
    for (var column = 0; column < _columns; column++) {
      final from = column * step;
      final area = Path()..moveTo(point(from).dx + 1, size.height);
      for (var i = from; i <= from + step; i++) {
        area.lineTo(
          point(i).dx.clamp(point(from).dx + 1, point(from + step).dx - 1),
          point(i).dy,
        );
      }
      area
        ..lineTo(point(from + step).dx - 1, size.height)
        ..close();
      final isReached = selected == null || from <= selected!;
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.light.withValues(alpha: isReached ? 0.34 : 0.08),
              AppColors.light.withValues(alpha: 0),
            ],
          ).createShader(Offset.zero & size),
      );
    }
  }

  void _paintLevel(
    Canvas canvas,
    Size size,
    Offset at,
    String text, {
    required bool isAbove,
  }) {
    final label = TextPainter(
      text: TextSpan(text: text, style: AppTypography.label),
      textDirection: TextDirection.ltr,
    )..layout();
    final left = (at.dx - label.width / 2).clamp(0.0, size.width - label.width);
    label
      ..paint(
        canvas,
        Offset(left, isAbove ? at.dy - label.height - 6 : at.dy + 6),
      )
      ..dispose();
  }

  void _paintTooltip(Canvas canvas, Size size, Offset marker, String text) {
    final label = TextPainter(
      text: TextSpan(
        text: text,
        style: AppTypography.label.copyWith(color: AppColors.bg),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = label.width + 28;
    final height = label.height + 16;
    final isBelow = marker.dy < height + 24;
    final left = (marker.dx - width / 2).clamp(0.0, size.width - width);
    final top = isBelow ? marker.dy + 22 : marker.dy - height - 22;
    final edge = isBelow ? top + 1 : top + height - 1;
    final tip = isBelow ? edge - 8 : edge + 8;
    final bubble = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, width, height),
          Radius.circular(height / 2),
        ),
      )
      ..addPolygon([
        Offset((marker.dx - 7).clamp(left + 10, left + width - 24), edge),
        Offset((marker.dx + 7).clamp(left + 24, left + width - 10), edge),
        Offset(marker.dx.clamp(left + 12, left + width - 12), tip),
      ], true);
    canvas.drawPath(bubble, Paint()..color = AppColors.ink);
    label
      ..paint(canvas, Offset(left + 14, top + 8))
      ..dispose();
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.shape != shape ||
      old.selected != selected ||
      old.fall != fall ||
      old.levels != levels;
}
