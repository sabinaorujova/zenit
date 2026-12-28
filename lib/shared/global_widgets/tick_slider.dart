import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_colors.dart';

class TickSlider extends StatelessWidget {
  const TickSlider({
    required this.steps,
    required this.step,
    required this.onChanged,
    super.key,
  });

  final int steps;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        void select(Offset position) {
          final next = (position.dx / constraints.maxWidth * steps)
              .round()
              .clamp(0, steps);
          if (next == step) return;
          HapticFeedback.selectionClick();
          onChanged(next);
        }

        return Semantics(
          slider: true,
          value: '$step',
          increasedValue: '${(step + 1).clamp(0, steps)}',
          decreasedValue: '${(step - 1).clamp(0, steps)}',
          onIncrease: () => onChanged((step + 1).clamp(0, steps)),
          onDecrease: () => onChanged((step - 1).clamp(0, steps)),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) => select(details.localPosition),
            onHorizontalDragUpdate: (details) => select(details.localPosition),
            child: CustomPaint(
              size: Size(constraints.maxWidth, 44.h),
              painter: _TickPainter(steps: steps, step: step),
            ),
          ),
        );
      },
    );
  }
}

class _TickPainter extends CustomPainter {
  const _TickPainter({required this.steps, required this.step});

  final int steps;
  final int step;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i <= steps; i++) {
      if (i == step) continue;
      final x = i / steps * (size.width - 2) + 1;
      final isPassed = i <= step;
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x, size.height - (isPassed ? 20 : 10)),
        Paint()
          ..color = isPassed ? AppColors.light : AppColors.track
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }
    final x = step / steps * (size.width - 2) + 1;
    final thumb = Rect.fromCenter(
      center: Offset(x, size.height / 2),
      width: 6,
      height: size.height,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(thumb, const Radius.circular(3)),
      Paint()..color = AppColors.flood,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.step != step || old.steps != steps;
}
