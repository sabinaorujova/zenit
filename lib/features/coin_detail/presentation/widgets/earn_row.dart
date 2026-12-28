import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/features/portfolio/domain/entities/stake.dart';
import 'package:zenit/features/staking/presentation/widgets/reward_counter.dart';
import 'package:zenit/shared/entities/coin.dart';

class EarnRow extends StatelessWidget {
  const EarnRow({
    required this.coin,
    required this.stake,
    required this.onTap,
    super.key,
  });

  final Coin coin;
  final Stake? stake;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.rowNote.copyWith(color: AppColors.gain);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 44.h,
          child: Row(
            children: [
              Text(
                LocaleKeys.earnTitle.tr(),
                style: AppTypography.rowNote.copyWith(color: AppColors.ink),
              ),
              const Spacer(),
              if (stake case final stake?)
                RewardCounter(stake: stake, symbol: coin.symbol, style: style)
              else
                Text(
                  LocaleKeys.earnYearly.tr(args: ['${coin.yearlyReward}']),
                  style: style,
                ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.ink2),
            ],
          ),
        ),
      ),
    );
  }
}
