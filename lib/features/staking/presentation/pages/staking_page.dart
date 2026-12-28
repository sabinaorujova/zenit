import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/features/staking/presentation/bloc/staking_cubit.dart';
import 'package:zenit/features/staking/presentation/widgets/orbit_ring.dart';
import 'package:zenit/features/staking/presentation/widgets/reward_counter.dart';
import 'package:zenit/shared/global_widgets/hold_button.dart';
import 'package:zenit/shared/global_widgets/info_row.dart';
import 'package:zenit/shared/global_widgets/lit_page.dart';
import 'package:zenit/shared/global_widgets/page_header.dart';
import 'package:zenit/shared/global_widgets/rolling_number.dart';
import 'package:zenit/shared/global_widgets/tick_slider.dart';
import 'package:zenit/shared/global_widgets/section_card.dart';

class StakingPage extends StatelessWidget {
  const StakingPage({super.key});

  static const _steps = 20;
  static const _lightBoost = 3.0;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StakingCubit>();
    final coin = cubit.coin;
    return BlocBuilder<StakingCubit, StakingState>(
      builder: (context, state) {
        final stake = state.stake;
        final total = state.available + (stake?.quantity ?? 0);
        final expected = state.quantity * coin.yearlyReward / 100;
        return LitPage(
          change: stake == null ? null : _lightBoost,
          child: SafeArea(
            minimum: EdgeInsets.all(AppSpacing.gutter),
            child: Column(
              children: [
                PageHeader(
                  title: '${coin.symbol} · ${LocaleKeys.earnTitle.tr()}',
                  canPop: true,
                ),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: OrbitRing(
                      coinId: coin.id,
                      share: total == 0 ? 0 : state.quantity / total,
                      isActive: stake != null,
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: AppDurations.medium,
                  child: stake == null
                      ? Text(
                          LocaleKeys.earnYearly.tr(
                            args: ['${coin.yearlyReward}'],
                          ),
                          style: AppTypography.title.copyWith(
                            color: AppColors.gain,
                          ),
                        )
                      : Column(
                          children: [
                            Text(
                              LocaleKeys.earnReward.tr(),
                              style: AppTypography.rowNote,
                            ),
                            RewardCounter(
                              stake: stake,
                              symbol: coin.symbol,
                              style: AppTypography.title.copyWith(
                                color: AppColors.gain,
                              ),
                            ),
                          ],
                        ),
                ),
                SizedBox(height: AppSpacing.xl),
                SectionCard(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          LocaleKeys.earnAmount.tr(),
                          style: AppTypography.rowNote,
                        ),
                        RollingNumber(
                          '${Money.quantity(state.quantity)} ${coin.symbol}',
                          style: AppTypography.row,
                        ),
                      ],
                    ),
                    if (stake == null)
                      TickSlider(
                        steps: _steps,
                        step: (state.share * _steps).round(),
                        onChanged: (step) => cubit.shareChanged(step / _steps),
                      ),
                    SizedBox(height: AppSpacing.md),
                    InfoRow(
                      label: LocaleKeys.earnExpected.tr(),
                      value:
                          '+${Money.quantity(expected)} ${coin.symbol} · ${Money.usd(expected * coin.price)}',
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  state.errorKey?.tr() ?? LocaleKeys.earnNote.tr(),
                  style: AppTypography.label,
                ),
                SizedBox(height: AppSpacing.lg),
                HoldButton(
                  key: ValueKey(stake == null),
                  label:
                      (stake == null
                              ? LocaleKeys.earnStart
                              : LocaleKeys.earnStop)
                          .tr(),
                  isEnabled: state.quantity > 0,
                  onConfirmed: cubit.confirmed,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
