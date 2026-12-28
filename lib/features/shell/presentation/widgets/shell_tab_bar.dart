import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class ShellTabBar extends StatelessWidget {
  const ShellTabBar({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final int selected;
  final ValueChanged<int> onSelected;

  static const _tabs = [
    (Icons.pie_chart_rounded, LocaleKeys.navPortfolio),
    (Icons.swap_horizontal_circle_rounded, LocaleKeys.navSwap),
    (Icons.watch_later_rounded, LocaleKeys.navSimulator),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSize.tabBar,
      child: SurfaceBox(
        radius: AppRadius.pill,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xs),
          child: Stack(
            children: [
              AnimatedAlign(
                duration: AppDurations.medium,
                curve: Curves.easeOutCubic,
                alignment: Alignment(selected / (_tabs.length - 1) * 2 - 1, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / _tabs.length,
                  child: SurfaceBox(
                    radius: AppRadius.pill,
                    isActive: true,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < _tabs.length; i++)
                    Expanded(child: _tab(i)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(int index) {
    final (icon, labelKey) = _tabs[index];
    final isSelected = index == selected;
    return Semantics(
      selected: isSelected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onSelected(index);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 26.w,
              color: isSelected ? AppColors.ink : AppColors.ink3,
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              labelKey.tr(),
              style: AppTypography.tab.copyWith(
                color: isSelected ? AppColors.ink : AppColors.ink3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
