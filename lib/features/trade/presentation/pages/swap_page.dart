import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/features/trade/presentation/bloc/swap_cubit.dart';
import 'package:zenit/features/trade/presentation/widgets/swap_card.dart';
import 'package:zenit/features/trade/presentation/widgets/settlement_steps.dart';
import 'package:zenit/features/trade/presentation/widgets/swap_skeleton.dart';
import 'package:zenit/features/trade/presentation/widgets/swap_terms.dart';
import 'package:zenit/shared/global_widgets/hold_button.dart';
import 'package:zenit/shared/global_widgets/loading_switch.dart';
import 'package:zenit/shared/global_widgets/page_header.dart';
import 'package:zenit/shared/global_widgets/success_mark.dart';
import 'package:zenit/shared/global_widgets/tick_slider.dart';
import 'package:zenit/shared/entities/coin.dart';

class SwapPage extends StatelessWidget {
  const SwapPage({super.key});

  Future<void> _restart(BuildContext context) async {
    final cubit = context.read<SwapCubit>();
    await Future<void>.delayed(AppDurations.success);
    if (!cubit.isClosed) await cubit.restarted();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SwapCubit, SwapState>(
      listenWhen: (before, after) =>
          before.stage != after.stage && after.stage == SwapStage.done,
      listener: (context, _) => _restart(context),
      builder: (context, state) {
        final (from, to) = (state.from, state.to);
        return LoadingSwitch(
          isLoading: from == null || to == null,
          skeleton: const SwapSkeleton(),
          builder: (context) => _stage(context, state, from!, to!),
        );
      },
    );
  }

  Widget _stage(BuildContext context, SwapState state, Coin from, Coin to) {
    return switch (state.stage) {
      SwapStage.editing => _form(context, state, from, to),
      SwapStage.settling => SettlementSteps(
        settled: state.settledSteps,
        total: SwapCubit.settlementSteps,
        orderId: state.orderId,
      ),
      SwapStage.done => SuccessMark(
        title: LocaleKeys.tradeDone.tr(),
        subtitle: '${from.symbol} → ${to.symbol}',
      ),
    };
  }

  Widget _form(BuildContext context, SwapState state, Coin from, Coin to) {
    final cubit = context.read<SwapCubit>();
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
          PageHeader(title: LocaleKeys.navSwap.tr()),
          SizedBox(height: AppSpacing.md),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _pair(context, state, from, to),
                  SizedBox(height: AppSpacing.lg),
                  _available(state, from, onMax: () => cubit.shareChanged(1)),
                  TickSlider(
                    steps: 20,
                    step: (state.share * 20).round(),
                    onChanged: (step) => cubit.shareChanged(step / 20),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  SwapTerms(state: state),
                ],
              ),
            ),
          ),
          SizedBox(height: AppSpacing.md),
          HoldButton(
            label: LocaleKeys.tradeHold.tr(),
            isEnabled: state.canConfirm,
            onConfirmed: cubit.confirmed,
          ),
        ],
      ),
    );
  }

  Widget _available(SwapState state, Coin from, {required VoidCallback onMax}) {
    final errorKey = state.errorKey;
    return Row(
      children: [
        Expanded(
          child: Text(
            errorKey?.tr() ??
                LocaleKeys.tradeAvailable.tr(
                  args: ['${Money.quantity(state.balance)} ${from.symbol}'],
                ),
            style: AppTypography.rowNote.copyWith(
              color: errorKey == null ? null : AppColors.loss,
            ),
          ),
        ),
        TextButton(
          onPressed: onMax,
          child: Text(
            LocaleKeys.tradeMax.tr(),
            style: AppTypography.rowNote.copyWith(color: AppColors.flood),
          ),
        ),
      ],
    );
  }

  Widget _pair(BuildContext context, SwapState state, Coin from, Coin to) {
    final cubit = context.read<SwapCubit>();
    final height = 104.h;
    final gap = AppSpacing.sm;
    Widget slot(Coin coin) {
      final isFrom = coin.id == from.id;
      return AnimatedPositioned(
        key: ValueKey(coin.id),
        duration: AppDurations.medium,
        curve: Curves.easeInOutCubic,
        top: isFrom ? 0 : height + gap,
        left: 0,
        right: 0,
        height: height,
        child: SwapCard(
          title: (isFrom ? LocaleKeys.tradeFrom : LocaleKeys.tradeReceive).tr(),
          coin: coin,
          quantity: isFrom ? state.quantity : state.quote.receive,
          coins: state.coins,
          onPicked: (picked) => cubit.picked(picked, isFrom: isFrom),
        ),
      );
    }

    final ordered = [from, to]..sort((a, b) => a.id.compareTo(b.id));
    return SizedBox(
      height: height * 2 + gap,
      child: Stack(
        children: [
          for (final coin in ordered) slot(coin),
          Align(
            child: IconButton.filled(
              onPressed: () {
                HapticFeedback.mediumImpact();
                cubit.flipped();
              },
              style: IconButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.bg,
              ),
              icon: AnimatedRotation(
                turns: state.isFlipped ? 0.5 : 0,
                duration: AppDurations.medium,
                child: const Icon(Icons.swap_vert_rounded),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
