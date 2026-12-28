import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/shared/global_widgets/line_chart.dart';
import 'package:zenit/shared/global_widgets/lit_page.dart';

class TargetLine extends StatefulWidget {
  const TargetLine({
    required this.low,
    required this.high,
    required this.target,
    required this.margin,
    this.isReached = false,
    this.onMoved,
    super.key,
  });

  final double low;
  final double high;
  final double target;
  final double margin;
  final bool isReached;
  final ValueChanged<double>? onMoved;

  @override
  State<TargetLine> createState() => _TargetLineState();
}

class _TargetLineState extends State<TargetLine> {
  static const _notch = 12;

  ValueNotifier<double>? _pressure;
  double? _dragY;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pressure = LitPage.pressureOf(context);
  }

  @override
  void didUpdateWidget(TargetLine old) {
    super.didUpdateWidget(old);
    if (old.isReached != widget.isReached) {
      _pressure?.value = widget.isReached ? 1 : 0;
    }
  }

  @override
  void deactivate() {
    _pressure?.value = 0;
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final top = widget.margin + LineChart.inset;
        final scale = (widget.high - widget.low) / (height - top * 2);
        final y = scale == 0
            ? height / 2
            : (top + (widget.high - widget.target) / scale).clamp(0.0, height);

        void drag(double delta) {
          final before = _dragY ?? y;
          final after = (before + delta).clamp(0.0, height);
          if (before ~/ _notch != after ~/ _notch) {
            HapticFeedback.selectionClick();
          }
          _dragY = after;
          widget.onMoved!(widget.high - (after - top) * scale);
        }

        final line = CustomPaint(
          size: Size.infinite,
          painter: _TargetPainter(
            y: y,
            text: Money.price(widget.target),
            isReached: widget.isReached,
            isEditing: widget.onMoved != null,
          ),
        );
        if (widget.onMoved == null) return IgnorePointer(child: line);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: (_) => _dragY = y,
          onVerticalDragUpdate: (details) => drag(details.delta.dy),
          onVerticalDragEnd: (_) => _dragY = null,
          child: line,
        );
      },
    );
  }
}

class _TargetPainter extends CustomPainter {
  const _TargetPainter({
    required this.y,
    required this.text,
    required this.isReached,
    required this.isEditing,
  });

  final double y;
  final String text;
  final bool isReached;
  final bool isEditing;

  @override
  void paint(Canvas canvas, Size size) {
    if (isReached) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = AppColors.light
          ..strokeWidth = 14
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }
    final stroke = Paint()
      ..color = AppColors.flood
      ..strokeWidth = isEditing || isReached ? 2 : 1.2;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(
        Offset(x, y),
        Offset(isReached ? x + 8 : x + 4, y),
        stroke,
      );
    }
    final label = TextPainter(
      text: TextSpan(
        text: isEditing ? '↕  $text' : text,
        style: AppTypography.label.copyWith(color: AppColors.bg),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final height = label.height + AppSpacing.md;
    final top = (y - height / 2).clamp(0.0, size.height - height);
    final tag = Rect.fromLTWH(0, top, label.width + AppSpacing.xl, height);
    canvas.drawRRect(
      RRect.fromRectAndRadius(tag, Radius.circular(height / 2)),
      Paint()..color = AppColors.flood,
    );
    label
      ..paint(canvas, Offset(AppSpacing.md, top + AppSpacing.md / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(_TargetPainter old) {
    return old.y != y ||
        old.text != text ||
        old.isReached != isReached ||
        old.isEditing != isEditing;
  }
}
