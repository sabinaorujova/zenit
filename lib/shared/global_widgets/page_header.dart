import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class PageHeader extends StatelessWidget {
  const PageHeader({
    required this.title,
    this.trailing,
    this.canPop = false,
    super.key,
  });

  final String title;
  final Widget? trailing;
  final bool canPop;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52.w,
      child: Row(
        children: [
          if (canPop) ...[
            Semantics(
              button: true,
              label: MaterialLocalizations.of(context).backButtonTooltip,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: SizedBox.square(
                  dimension: 44.w,
                  child: SurfaceBox(
                    radius: AppRadius.pill,
                    child: const Center(
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
          ],
          Expanded(child: Text(title, style: AppTypography.title)),
          ?trailing,
        ],
      ),
    );
  }
}
