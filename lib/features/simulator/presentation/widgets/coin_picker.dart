import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/global_widgets/coin_glyph.dart';

class CoinPicker extends StatelessWidget {
  const CoinPicker({
    required this.coins,
    required this.selected,
    required this.onPicked,
    super.key,
  });

  final List<Coin> coins;
  final Coin selected;
  final ValueChanged<Coin> onPicked;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [for (final coin in coins) _option(coin)],
    );
  }

  Widget _option(Coin coin) {
    final isSelected = coin.id == selected.id;
    return Semantics(
      button: true,
      selected: isSelected,
      label: coin.name,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onPicked(coin);
        },
        child: Column(
          children: [
            AnimatedContainer(
              duration: AppDurations.medium,
              curve: Curves.easeOutCubic,
              width: 52.w,
              height: 52.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.flood : AppColors.surface,
                border: Border.all(
                  color: isSelected ? AppColors.flood : AppColors.border,
                ),
              ),
              child: CoinGlyph(
                coinId: coin.id,
                size: 22,
                color: isSelected ? AppColors.bg : AppColors.ink2,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              coin.symbol,
              style: AppTypography.label.copyWith(
                color: isSelected ? AppColors.ink : AppColors.ink2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
