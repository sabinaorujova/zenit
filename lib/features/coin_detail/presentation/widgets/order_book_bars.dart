import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/features/market/domain/entities/order_book.dart';

class OrderBookBars extends StatelessWidget {
  const OrderBookBars({required this.book, super.key});

  final OrderBook book;

  @override
  Widget build(BuildContext context) {
    final buyers = (book.buyerShare * 100).round();
    return Column(
      children: [
        _ends(
          Text(
            LocaleKeys.marketBuyers.tr(args: ['$buyers']),
            style: AppTypography.label.copyWith(color: AppColors.gain),
          ),
          Text(
            LocaleKeys.marketSellers.tr(args: ['${100 - buyers}']),
            style: AppTypography.label.copyWith(color: AppColors.loss),
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        TweenAnimationBuilder<List<double>>(
          tween: _LevelsTween(end: [...book.bidDepth, ...book.askDepth]),
          duration: AppDurations.medium,
          curve: Curves.easeOutCubic,
          builder: (context, sizes, _) => CustomPaint(
            size: Size(double.infinity, 32.h),
            painter: _BarsPainter(sizes),
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        _ends(
          Text(Money.price(book.lowest), style: AppTypography.label),
          Text(Money.price(book.highest), style: AppTypography.label),
        ),
      ],
    );
  }

  Widget _ends(Widget start, Widget end) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [start, end],
    );
  }
}

class _LevelsTween extends Tween<List<double>> {
  _LevelsTween({super.end});

  @override
  List<double> lerp(double t) => [
    for (var i = 0; i < end!.length; i++) begin![i] + (end![i] - begin![i]) * t,
  ];
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(this.sizes);

  final List<double> sizes;

  static const _gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final half = sizes.length ~/ 2;
    final slot = size.width / sizes.length;
    final peak = sizes.reduce((a, b) => a > b ? a : b);
    for (final (index, value) in sizes.indexed) {
      final isBid = index < half;
      final column = isBid ? half - 1 - index : index;
      final height = value / peak * size.height;
      final bar = Rect.fromLTWH(
        column * slot + _gap / 2,
        size.height - height,
        slot - _gap,
        height,
      );
      final depth = isBid ? index / half : (index - half) / half;
      canvas.drawRRect(
        RRect.fromRectAndRadius(bar, const Radius.circular(2)),
        Paint()
          ..color = (isBid ? AppColors.gain : AppColors.loss).withValues(
            alpha: 0.9 - depth * 0.6,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => old.sizes != sizes;
}
