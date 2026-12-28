import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/features/trade/presentation/bloc/order_cubit.dart';
import 'package:zenit/features/trade/presentation/widgets/amount_keypad.dart';
import 'package:zenit/shared/global_widgets/choice_chips.dart';
import 'package:zenit/shared/global_widgets/lit_page.dart';
import 'package:zenit/shared/global_widgets/hold_button.dart';
import 'package:zenit/shared/global_widgets/info_row.dart';
import 'package:zenit/shared/global_widgets/page_header.dart';
import 'package:zenit/shared/global_widgets/rolling_number.dart';
import 'package:zenit/shared/global_widgets/section_card.dart';
import 'package:zenit/shared/global_widgets/success_mark.dart';

class OrderPage extends StatelessWidget {
  const OrderPage({super.key});

  static const _amounts = [50.0, 100.0, 500.0, 1000.0];
  static const _shares = [0.25, 0.5, 1.0];

  Future<void> _close(BuildContext context) async {
    final navigator = Navigator.of(context);
    await Future<void>.delayed(AppDurations.success);
    if (context.mounted) navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderCubit>();
    final order = cubit.order;
    final coin = order.coin;
    final isBuy = order.side == OrderSide.buy;
    return LitPage(
      child: BlocConsumer<OrderCubit, OrderState>(
        listenWhen: (before, after) => !before.isDone && after.isDone,
        listener: (context, _) => _close(context),
        builder: (context, state) {
          final quote = cubit.quote;
          final received = isBuy
              ? '${Money.quantity(quote.receive)} ${coin.symbol}'
              : Money.usd(quote.receive);
          if (state.isDone) {
            return SuccessMark(
              title: LocaleKeys.tradeDone.tr(),
              subtitle: '+$received',
            );
          }
          return SafeArea(
            minimum: EdgeInsets.all(AppSpacing.gutter),
            child: Column(
              children: [
                PageHeader(
                  title:
                      '${coin.symbol} · ${(isBuy ? LocaleKeys.coinBuy : LocaleKeys.coinSell).tr()}',
                  canPop: true,
                ),
                const Spacer(),
                RollingNumber(
                  Money.typed(state.input),
                  style: AppTypography.balance,
                ),
                Text(
                  state.errorKey?.tr() ??
                      LocaleKeys.tradeAvailable.tr(
                        args: [Money.usd(order.limit)],
                      ),
                  style: AppTypography.rowNote,
                ),
                const Spacer(),
                if (isBuy)
                  ChoiceChips<double>(
                    values: _amounts,
                    selected: _amounts.contains(state.amount)
                        ? state.amount
                        : null,
                    label: (value) => Money.usd(value, decimals: 0),
                    onSelected: cubit.amountPicked,
                  )
                else
                  ChoiceChips<double>(
                    values: _shares,
                    selected: state.share,
                    label: (value) => value == 1
                        ? LocaleKeys.tradeMax.tr()
                        : '${(value * 100).round()}%',
                    onSelected: cubit.sharePicked,
                  ),
                SizedBox(height: AppSpacing.md),
                SectionCard(
                  children: [
                    InfoRow(
                      label: LocaleKeys.tradeRate.tr(),
                      value: '1 ${coin.symbol} = ${Money.price(coin.price)}',
                    ),
                    InfoRow(
                      label: LocaleKeys.tradeReceive.tr(),
                      value: received,
                    ),
                    InfoRow(
                      label: LocaleKeys.tradeFee.tr(),
                      value: Money.usd(quote.fee),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                AmountKeypad(onKey: cubit.keyPressed, onErase: cubit.erased),
                SizedBox(height: AppSpacing.md),
                HoldButton(
                  label: LocaleKeys.tradeHold.tr(),
                  isEnabled: cubit.canConfirm,
                  onConfirmed: cubit.confirmed,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
