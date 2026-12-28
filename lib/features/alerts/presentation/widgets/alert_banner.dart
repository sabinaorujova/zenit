import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/features/alerts/domain/entities/price_alert.dart';
import 'package:zenit/features/alerts/presentation/bloc/alerts_cubit.dart';
import 'package:zenit/shared/global_widgets/coin_badge.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class AlertBannerHost extends StatelessWidget {
  const AlertBannerHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned(
          top: MediaQuery.paddingOf(context).top,
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          child: BlocConsumer<AlertsCubit, AlertsState>(
            listenWhen: (before, after) =>
                after.reached != null && before.reached != after.reached,
            listener: (_, _) => HapticFeedback.heavyImpact(),
            buildWhen: (before, after) => before.reached != after.reached,
            builder: (context, state) => AnimatedSwitcher(
              duration: AppDurations.medium,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, -0.6),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: switch (state.reached) {
                null => const SizedBox.shrink(),
                final alert => _Banner(
                  key: ValueKey(alert),
                  alert: alert,
                  onTap: context.read<AlertsCubit>().dismissed,
                ),
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.alert, required this.onTap, super.key});

  final PriceAlert alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        liveRegion: true,
        child: GestureDetector(
          onTap: onTap,
          child: SurfaceBox(
            radius: AppRadius.panel,
            child: ColoredBox(
              color: AppColors.raised.withValues(alpha: 0.7),
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    CoinBadge(coinId: alert.coin.id, size: 44),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            LocaleKeys.coinAlertReached.tr(
                              args: [alert.coin.name],
                            ),
                            style: AppTypography.rowNote,
                          ),
                          Text(
                            Money.price(alert.target),
                            style: AppTypography.row,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.notifications_active_rounded,
                      color: AppColors.flood,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
