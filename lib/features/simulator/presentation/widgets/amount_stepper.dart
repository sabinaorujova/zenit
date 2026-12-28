import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/shared/global_widgets/rolling_number.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class AmountStepper extends StatelessWidget {
  const AmountStepper({
    required this.amounts,
    required this.amount,
    required this.onPicked,
    super.key,
  });

  final List<double> amounts;
  final double amount;
  final ValueChanged<double> onPicked;

  @override
  Widget build(BuildContext context) {
    final index = amounts.indexOf(amount);
    return SizedBox(
      height: 44.h,
      child: SurfaceBox(
        radius: AppRadius.pill,
        child: Row(
          children: [
            _step(Icons.remove_rounded, index - 1),
            Expanded(
              child: Center(
                child: RollingNumber(
                  Money.usd(amount, decimals: 0),
                  style: AppTypography.row,
                ),
              ),
            ),
            _step(Icons.add_rounded, index + 1),
          ],
        ),
      ),
    );
  }

  Widget _step(IconData icon, int index) {
    final target = index >= 0 && index < amounts.length ? amounts[index] : null;
    return Semantics(
      button: true,
      enabled: target != null,
      label: target == null ? null : Money.usd(target, decimals: 0),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: target == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onPicked(target);
              },
        child: SizedBox(
          width: 44.w,
          height: double.infinity,
          child: Icon(
            icon,
            size: 20.w,
            color: target == null ? AppColors.track : AppColors.flood,
          ),
        ),
      ),
    );
  }
}
