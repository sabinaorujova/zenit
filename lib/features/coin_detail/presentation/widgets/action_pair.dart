import 'package:flutter/material.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class ActionPair extends StatelessWidget {
  const ActionPair({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    super.key,
  });

  final String primary;
  final VoidCallback onPrimary;
  final String secondary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSize.action,
      child: Row(
        children: [
          if (onSecondary != null) ...[
            Expanded(
              child: Semantics(
                button: true,
                child: GestureDetector(
                  onTap: onSecondary,
                  child: SurfaceBox(
                    radius: AppRadius.pill,
                    child: Center(
                      child: Text(secondary, style: AppTypography.action),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: SizedBox.expand(
              child: FilledButton(
                onPressed: onPrimary,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  foregroundColor: AppColors.bg,
                ),
                child: Text(
                  primary,
                  style: AppTypography.action.copyWith(color: AppColors.bg),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
