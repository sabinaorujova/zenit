import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/global_widgets/section_card.dart';
import 'package:zenit/shared/global_widgets/skeleton.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class PortfolioSkeleton extends StatelessWidget {
  const PortfolioSkeleton({super.key});

  static const _tiles = 4;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        MediaQuery.paddingOf(context).top + AppSpacing.md,
        AppSpacing.gutter,
        AppSize.tabBarReserve,
      ),
      children: [
        _header(),
        SizedBox(height: AppSpacing.xl),
        ..._balance(),
        SizedBox(height: AppSpacing.xl),
        _start(SkeletonText(AppTypography.row, width: 148)),
        SizedBox(height: AppSpacing.md),
        _allocation(),
        SizedBox(height: AppSpacing.xl),
        SkeletonBox(height: 44.h),
        SizedBox(height: AppSpacing.md),
        SectionCard(children: [for (var i = 0; i < _tiles; i++) _position()]),
      ],
    );
  }

  Widget _start(Widget child) =>
      Align(alignment: Alignment.centerLeft, child: child);

  Widget _header() {
    return Row(
      children: [
        Text('Zenit', style: AppTypography.title),
        const Spacer(),
        SkeletonBox.circle(44.w),
        SizedBox(width: AppSpacing.sm),
        SkeletonBox.circle(44.w),
      ],
    );
  }

  List<Widget> _balance() {
    return [
      _start(SkeletonText(AppTypography.rowNote, width: 96)),
      _start(SkeletonText(AppTypography.balance, width: 236)),
      _start(SkeletonText(AppTypography.rowNote, width: 128)),
      SizedBox(height: AppSpacing.md),
      SkeletonRow(AppTypography.rowNote, start: 104, end: 128),
    ];
  }

  Widget _allocation() {
    return SizedBox(
      height: 88.h,
      child: Row(
        children: [
          for (var i = 0; i < _tiles; i++) ...[
            if (i > 0) SizedBox(width: AppSpacing.sm),
            Expanded(child: _tile()),
          ],
        ],
      ),
    );
  }

  Widget _tile() {
    return SurfaceBox(
      radius: AppRadius.segment,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SkeletonBox.circle(18.w),
            SkeletonText(AppTypography.label, width: 32),
            SkeletonBox(height: 4.h),
          ],
        ),
      ),
    );
  }

  Widget _position() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          SkeletonBox.circle(52.w),
          SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonText(AppTypography.row, width: 88),
              SkeletonText(AppTypography.rowNote, width: 60),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SkeletonText(AppTypography.row, width: 92),
              SkeletonText(AppTypography.rowNote, width: 52),
            ],
          ),
        ],
      ),
    );
  }
}
