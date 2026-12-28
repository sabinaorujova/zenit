import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/global_widgets/page_header.dart';
import 'package:zenit/shared/global_widgets/section_card.dart';
import 'package:zenit/shared/global_widgets/skeleton.dart';

class SimulatorSkeleton extends StatelessWidget {
  const SimulatorSkeleton({super.key});

  static const _coins = 5;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        MediaQuery.paddingOf(context).top + AppSpacing.md,
        AppSpacing.gutter,
        AppSize.tabBarReserve,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(title: LocaleKeys.simulatorTitle.tr()),
          SizedBox(height: AppSpacing.sm),
          ..._choices(),
          SizedBox(height: AppSpacing.lg),
          SkeletonText(AppTypography.balance, width: 188),
          SkeletonRow(AppTypography.row, start: 80, end: 116),
          SizedBox(height: AppSpacing.md),
          const Expanded(child: SkeletonChart()),
          SkeletonRow(AppTypography.label, start: 60, end: 60),
          SizedBox(height: AppSpacing.sm),
          SectionCard(
            children: [
              SkeletonRow(AppTypography.rowNote, start: 148, end: 60),
              const SectionDivider(),
              SizedBox(
                height: 48,
                child: SkeletonRow(AppTypography.row, start: 108, end: 28),
              ),
              SkeletonBox(height: 44.h, radius: AppRadius.segment),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          SkeletonText(AppTypography.label, width: 240),
        ],
      ),
    );
  }

  List<Widget> _choices() {
    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < _coins; i++)
            Column(
              children: [
                SkeletonBox.circle(52.w),
                SizedBox(height: AppSpacing.sm),
                SkeletonText(AppTypography.label, width: 32),
              ],
            ),
        ],
      ),
      SizedBox(height: AppSpacing.lg),
      Row(
        children: [
          Expanded(flex: 3, child: SkeletonBox(height: 44.h)),
          SizedBox(width: AppSpacing.sm),
          Expanded(flex: 4, child: SkeletonBox(height: 44.h)),
        ],
      ),
    ];
  }
}
