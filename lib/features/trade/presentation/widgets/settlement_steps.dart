import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';
import 'package:zenit/shared/global_widgets/lit_page.dart';

class SettlementSteps extends StatefulWidget {
  const SettlementSteps({
    required this.settled,
    required this.total,
    required this.orderId,
    super.key,
  });

  final int settled;
  final int total;
  final String orderId;

  @override
  State<SettlementSteps> createState() => _SettlementStepsState();
}

class _SettlementStepsState extends State<SettlementSteps> {
  static const _icons = [
    Icons.lock_outline_rounded,
    Icons.swap_horiz_rounded,
    Icons.account_balance_wallet_outlined,
  ];

  ValueNotifier<double>? _pressure;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pressure = LitPage.pressureOf(context);
  }

  @override
  void didUpdateWidget(SettlementSteps old) {
    super.didUpdateWidget(old);
    if (old.settled == widget.settled) return;
    HapticFeedback.mediumImpact();
    _pressure?.value = widget.settled / widget.total;
  }

  @override
  void deactivate() {
    _pressure?.value = 0;
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedSwitcher(
          duration: AppDurations.fast,
          child: Text(
            _title.tr(),
            key: ValueKey(_title),
            style: AppTypography.title,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Text(
          LocaleKeys.tradeOrder.tr(args: [widget.orderId]),
          style: AppTypography.rowNote,
        ),
        SizedBox(height: AppSpacing.xxl),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (index, icon) in _icons.indexed) ...[
              if (index > 0) _Link(isJoined: widget.settled > index),
              _Step(
                icon: icon,
                isDone: widget.settled > index,
                isNext: widget.settled == index,
              ),
            ],
          ],
        ),
      ],
    );
  }

  String get _title => switch (widget.settled) {
    0 => LocaleKeys.tradeStepLocked,
    1 => LocaleKeys.tradeStepExchange,
    _ => LocaleKeys.tradeStepCredit,
  };
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.isDone, required this.isNext});

  final IconData icon;
  final bool isDone;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: AppDurations.medium,
      opacity: isDone || isNext ? 1 : 0.35,
      child: SizedBox.square(
        dimension: 72.w,
        child: SurfaceBox(
          radius: AppRadius.segment,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: AnimatedFractionallySizedBox(
                  duration: isDone
                      ? AppDurations.fast
                      : AppDurations.settlement,
                  alignment: Alignment.bottomCenter,
                  heightFactor: isDone ? 1 : 0,
                  child: const ColoredBox(color: AppColors.flood),
                ),
              ),
              AnimatedSwitcher(
                duration: AppDurations.fast,
                child: isDone
                    ? Icon(Icons.check_rounded, size: 28.w, color: AppColors.bg)
                    : Icon(icon, size: 24.w, color: AppColors.ink2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.isJoined});

  final bool isJoined;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28.w,
      height: 4.h,
      child: ColoredBox(
        color: AppColors.track,
        child: AnimatedFractionallySizedBox(
          duration: AppDurations.medium,
          curve: Curves.easeOutCubic,
          alignment: Alignment.centerLeft,
          widthFactor: isJoined ? 1 : 0,
          child: const ColoredBox(color: AppColors.flood),
        ),
      ),
    );
  }
}
