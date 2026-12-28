import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/shared/global_widgets/coin_glyph.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class CoinBadge extends StatelessWidget {
  const CoinBadge({required this.coinId, this.size = 52, super.key});

  final String coinId;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size.w,
      child: SurfaceBox(
        radius: AppRadius.pill,
        child: Center(
          child: CoinGlyph(coinId: coinId, size: size * 0.46),
        ),
      ),
    );
  }
}
