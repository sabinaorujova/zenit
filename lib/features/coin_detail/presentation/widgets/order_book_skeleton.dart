import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/global_widgets/skeleton.dart';

class OrderBookSkeleton extends StatelessWidget {
  const OrderBookSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SkeletonRow(AppTypography.label, start: 64, end: 72),
        SizedBox(height: AppSpacing.xs),
        SkeletonBox(height: 32.h, radius: 8.r),
        SizedBox(height: AppSpacing.xs),
        SkeletonRow(AppTypography.label, start: 76, end: 76),
      ],
    );
  }
}
