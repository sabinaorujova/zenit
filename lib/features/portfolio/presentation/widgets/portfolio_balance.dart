import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/features/portfolio/presentation/bloc/portfolio_cubit.dart';
import 'package:zenit/shared/global_widgets/private_amount.dart';

class PortfolioBalance extends StatelessWidget {
  const PortfolioBalance({required this.state, super.key});

  final PortfolioState state;

  @override
  Widget build(BuildContext context) {
    final selected = state.selected;
    final change = selected?.coin.dayChange ?? state.dayChange;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          selected?.coin.name ?? LocaleKeys.portfolioTotal.tr(),
          style: AppTypography.rowNote,
        ),
        PrivateAmount(
          Money.usd(selected?.value ?? state.total),
          isHidden: state.isPrivate,
          style: AppTypography.balance,
        ),
        Text(
          '${Money.percent(change)} ${LocaleKeys.portfolioToday.tr()}',
          style: AppTypography.rowNote.copyWith(color: _tone(change)),
        ),
        SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(LocaleKeys.portfolioProfit.tr(), style: AppTypography.rowNote),
            Row(
              children: [
                PrivateAmount(
                  Money.signed(state.profit),
                  isHidden: state.isPrivate,
                  style: AppTypography.rowNote.copyWith(
                    color: _tone(state.profit),
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Text(
                  Money.percent(state.profitPercent),
                  style: AppTypography.rowNote.copyWith(
                    color: _tone(state.profit),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Color _tone(double value) => value >= 0 ? AppColors.gain : AppColors.loss;
}
