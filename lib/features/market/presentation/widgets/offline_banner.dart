import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/features/market/presentation/bloc/connection_cubit.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectionCubit>().state;
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: AppDurations.medium,
        child: isOnline
            ? const SizedBox.shrink()
            : Material(
                type: MaterialType.transparency,
                child: SurfaceBox(
                  radius: AppRadius.pill,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.wifi_off_rounded,
                          size: 16.w,
                          color: AppColors.loss,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          LocaleKeys.errorsOffline.tr(),
                          style: AppTypography.label.copyWith(
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
