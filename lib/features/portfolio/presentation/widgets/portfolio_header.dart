import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class PortfolioHeader extends StatelessWidget {
  const PortfolioHeader({
    required this.isPrivate,
    required this.onPrivacyToggled,
    super.key,
  });

  final bool isPrivate;
  final VoidCallback onPrivacyToggled;

  @override
  Widget build(BuildContext context) {
    final locales = context.supportedLocales;
    return Row(
      children: [
        Expanded(child: Text('Zenit', style: AppTypography.title)),
        _button(
          label: LocaleKeys.portfolioPrivacy.tr(),
          onTap: () {
            HapticFeedback.selectionClick();
            onPrivacyToggled();
          },
          child: Icon(
            isPrivate ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            size: 20.w,
            color: AppColors.ink,
          ),
        ),
        SizedBox(width: AppSpacing.sm),
        _button(
          onTap: () => context.setLocale(
            locales[(locales.indexOf(context.locale) + 1) % locales.length],
          ),
          child: Text(
            context.locale.languageCode.toUpperCase(),
            style: AppTypography.label.copyWith(color: AppColors.ink),
          ),
        ),
      ],
    );
  }

  Widget _button({
    required VoidCallback onTap,
    required Widget child,
    String? label,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 44.w,
          child: SurfaceBox(
            radius: AppRadius.pill,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
