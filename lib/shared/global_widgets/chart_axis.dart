import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/core/utils/chart_time.dart';

class ChartAxis extends StatelessWidget {
  const ChartAxis({required this.span, super.key});

  final Duration span;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final label in ChartTime.axis(span, context.locale.languageCode))
          Text(label, style: AppTypography.label),
      ],
    );
  }
}
