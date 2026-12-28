import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/features/market/domain/entities/market_mood.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class MoodGauge extends StatelessWidget {
  const MoodGauge({required this.mood, required this.coinCount, super.key});

  final MarketMood mood;
  final int coinCount;

  @override
  Widget build(BuildContext context) {
    return SurfaceBox(
      radius: AppRadius.panel,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.marketMood.tr(),
                    style: AppTypography.rowNote,
                  ),
                  Text(_label.tr(), style: AppTypography.title),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    LocaleKeys.marketMoodNote.tr(args: ['$coinCount']),
                    style: AppTypography.label,
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.md),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: mood.score),
              duration: AppDurations.slow,
              curve: Curves.easeOutBack,
              builder: (context, score, _) => SizedBox(
                width: 116.w,
                height: 66.w,
                child: CustomPaint(
                  painter: _GaugePainter(score),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Text(
                      '${score.round()}',
                      style: AppTypography.amount,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _label => switch (mood.level) {
    MoodLevel.fear => LocaleKeys.marketFear,
    MoodLevel.neutral => LocaleKeys.marketNeutral,
    MoodLevel.greed => LocaleKeys.marketGreed,
  };
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter(this.score);

  final double score;

  static const _ticks = 25;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 6);
    final radius = size.width / 2 - 2;
    final reached = score / 100 * (_ticks - 1);
    for (var i = 0; i < _ticks; i++) {
      final ratio = i / (_ticks - 1);
      final direction = Offset(-cos(pi * ratio), -sin(pi * ratio));
      final closeness = max(0.0, 1 - (i - reached).abs() / 2);
      final tone = ratio < 0.5
          ? Color.lerp(AppColors.loss, AppColors.flood, ratio * 2)!
          : Color.lerp(AppColors.flood, AppColors.gain, ratio * 2 - 1)!;
      canvas.drawLine(
        center + direction * (radius - 10 - closeness * 8),
        center + direction * radius,
        Paint()
          ..color = i <= reached.round() ? tone : AppColors.track
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.score != score;
}
