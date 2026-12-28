import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart' hide Simulation;
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/features/simulator/domain/entities/simulation.dart';
import 'package:zenit/shared/global_widgets/rolling_number.dart';

class SimulationSummary extends StatelessWidget {
  const SimulationSummary({
    required this.simulation,
    required this.scrubIndex,
    required this.isDepositDrawn,
    super.key,
  });

  final Simulation simulation;
  final int? scrubIndex;
  final bool isDepositDrawn;

  @override
  Widget build(BuildContext context) {
    final change = simulation.changeAt(scrubIndex);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RollingNumber(
          Money.usd(simulation.valueAt(scrubIndex)),
          style: AppTypography.balance,
          isInstant: scrubIndex != null,
        ),
        Row(
          children: [
            Text(
              Money.percent(change),
              style: AppTypography.row.copyWith(
                color: change >= 0 ? AppColors.gain : AppColors.loss,
              ),
            ),
            const Spacer(),
            if (isDepositDrawn) ...[
              SizedBox(
                width: AppSpacing.md,
                height: 3,
                child: const ColoredBox(color: AppColors.accent),
              ),
              SizedBox(width: AppSpacing.xs),
            ],
            Text(
              '${LocaleKeys.simulatorInvested.tr()} ${Money.usd(simulation.deposits[scrubIndex ?? simulation.deposits.length - 1], decimals: 0)}',
              style: AppTypography.rowNote,
            ),
          ],
        ),
      ],
    );
  }
}
