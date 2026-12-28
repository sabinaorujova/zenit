import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    super.key,
  });

  final List<T> values;
  final T? selected;
  final String Function(T value) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final index = selected == null ? -1 : values.indexOf(selected as T);
    return SizedBox(
      height: 44.h,
      child: SurfaceBox(
        radius: AppRadius.pill,
        child: Stack(
          children: [
            if (index >= 0)
              AnimatedAlign(
                duration: AppDurations.medium,
                curve: Curves.easeOutCubic,
                alignment: Alignment(
                  values.length == 1 ? 0 : index / (values.length - 1) * 2 - 1,
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / values.length,
                  child: SurfaceBox(
                    radius: AppRadius.pill,
                    isActive: true,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            Row(
              children: [
                for (final value in values) Expanded(child: _option(value)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(T value) {
    final isSelected = value == selected;
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onSelected(value);
        },
        child: Center(
          child: Text(
            label(value),
            style: AppTypography.label.copyWith(
              color: isSelected ? AppColors.ink : AppColors.ink2,
            ),
          ),
        ),
      ),
    );
  }
}
