import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/global_widgets/page_header.dart';
import 'package:zenit/shared/global_widgets/section_card.dart';
import 'package:zenit/shared/global_widgets/skeleton.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class SwapSkeleton extends StatelessWidget {
  const SwapSkeleton({super.key});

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
        children: [
          PageHeader(title: LocaleKeys.navSwap.tr()),
          SizedBox(height: AppSpacing.md),
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                children: [
                  _coin(),
                  SizedBox(height: AppSpacing.sm),
                  _coin(),
                  SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: 48,
                    child: SkeletonRow(
                      AppTypography.rowNote,
                      start: 156,
                      end: 48,
                    ),
                  ),
                  SkeletonBox(height: 44.h, radius: AppRadius.segment),
                  SizedBox(height: AppSpacing.lg),
                  SectionCard(
                    children: [
                      SkeletonRow(AppTypography.rowNote, start: 48, end: 164),
                      SizedBox(height: AppSpacing.sm),
                      SkeletonRow(AppTypography.rowNote, start: 116, end: 56),
                      SizedBox(height: AppSpacing.sm),
                      SkeletonRow(AppTypography.rowNote, start: 56, end: 80),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(height: AppSize.action),
        ],
      ),
    );
  }

  Widget _coin() {
    return SizedBox(
      height: 104.h,
      child: SurfaceBox(
        radius: AppRadius.panel,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              SkeletonBox.circle(52.w),
              SizedBox(width: AppSpacing.md),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonText(AppTypography.label, width: 56),
                  SkeletonText(AppTypography.row, width: 72),
                ],
              ),
              const Spacer(),
              SkeletonText(AppTypography.amount, width: 100),
            ],
          ),
        ),
      ),
    );
  }
}
