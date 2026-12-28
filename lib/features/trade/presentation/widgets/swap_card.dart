import 'package:flutter/material.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/global_widgets/coin_badge.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';
import 'package:zenit/shared/global_widgets/rolling_number.dart';

class SwapCard extends StatelessWidget {
  const SwapCard({
    required this.title,
    required this.coin,
    required this.quantity,
    required this.coins,
    required this.onPicked,
    super.key,
  });

  final String title;
  final Coin coin;
  final double quantity;
  final List<Coin> coins;
  final ValueChanged<Coin> onPicked;

  Future<void> _pick(BuildContext context) async {
    final picked = await showModalBottomSheet<Coin>(
      context: context,
      backgroundColor: AppColors.raised,
      builder: (context) => SafeArea(
        minimum: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in coins)
              ListTile(
                leading: CoinBadge(coinId: option.id, size: 44),
                title: Text(option.name, style: AppTypography.row),
                trailing: Text(
                  Money.price(option.price),
                  style: AppTypography.rowNote,
                ),
                onTap: () => Navigator.pop(context, option),
              ),
          ],
        ),
      ),
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pick(context),
      child: SurfaceBox(
        radius: AppRadius.panel,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              CoinBadge(coinId: coin.id),
              SizedBox(width: AppSpacing.md),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.label),
                  Row(
                    children: [
                      Text(coin.symbol, style: AppTypography.row),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.ink2,
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: RollingNumber(
                    Money.quantity(quantity),
                    style: AppTypography.amount,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
