import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/features/portfolio/presentation/bloc/portfolio_cubit.dart';
import 'package:zenit/shared/global_widgets/coin_badge.dart';
import 'package:zenit/shared/global_widgets/private_amount.dart';
import 'package:zenit/shared/global_widgets/rolling_number.dart';
import 'package:zenit/shared/global_widgets/sparkline.dart';
import 'package:zenit/shared/global_widgets/tick_flash.dart';

class PositionTile extends StatelessWidget {
  const PositionTile({
    required this.position,
    required this.state,
    required this.onTap,
    super.key,
  });

  final Position position;
  final PortfolioState state;
  final ValueChanged<Rect> onTap;

  bool get _isMarket => state.view == PortfolioView.market;

  @override
  Widget build(BuildContext context) {
    final coin = position.coin;
    final tone = coin.dayChange >= 0 ? AppColors.gain : AppColors.loss;
    final isMuted = state.selectedId != null && state.selectedId != coin.id;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(_bounds(context)),
      child: AnimatedOpacity(
        duration: AppDurations.fast,
        opacity: isMuted ? 0.35 : 1,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              Hero(
                tag: coin.id,
                child: CoinBadge(coinId: coin.id),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(coin.name, style: AppTypography.row, maxLines: 1),
                    Text(_note, style: AppTypography.rowNote),
                  ],
                ),
              ),
              Sparkline(points: state.trends[coin.id] ?? const [], color: tone),
              SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 104.w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TickFlash(value: coin.price, builder: _figure),
                    Text(
                      Money.percent(coin.dayChange),
                      style: AppTypography.rowNote.copyWith(color: tone),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Rect _bounds(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  String get _note {
    if (_isMarket) return position.coin.symbol;
    return state.isPrivate ? '••••' : Money.quantity(position.quantity);
  }

  Widget _figure(Color color) {
    final style = AppTypography.row.copyWith(color: color);
    if (_isMarket) {
      return RollingNumber(Money.price(position.coin.price), style: style);
    }
    return PrivateAmount(
      Money.usd(position.value),
      isHidden: state.isPrivate,
      mask: r'$••••',
      style: style,
    );
  }
}
