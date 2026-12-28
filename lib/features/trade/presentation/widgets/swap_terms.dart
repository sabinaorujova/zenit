import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/features/trade/presentation/bloc/swap_cubit.dart';
import 'package:zenit/features/trade/presentation/widgets/quote_ring.dart';
import 'package:zenit/shared/global_widgets/info_row.dart';
import 'package:zenit/shared/global_widgets/rolling_number.dart';
import 'package:zenit/shared/global_widgets/section_card.dart';

class SwapTerms extends StatelessWidget {
  const SwapTerms({required this.state, super.key});

  final SwapState state;

  @override
  Widget build(BuildContext context) {
    final (from, to) = (state.from!, state.to!);
    return SectionCard(
      children: [
        Row(
          children: [
            Text(LocaleKeys.tradeRate.tr(), style: AppTypography.rowNote),
            SizedBox(width: AppSpacing.sm),
            QuoteRing(quoteId: state.quoteId),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: RollingNumber(
                  '1 ${from.symbol} = ${Money.quantity(state.rate)} ${to.symbol}',
                  style: AppTypography.rowNote.copyWith(color: AppColors.ink),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.xs),
        InfoRow(
          label: LocaleKeys.tradeFee.tr(),
          value: Money.usd(state.quote.fee),
        ),
        InfoRow(
          label: LocaleKeys.tradeValue.tr(),
          value: Money.usd(state.quote.receive * to.price),
        ),
      ],
    );
  }
}
