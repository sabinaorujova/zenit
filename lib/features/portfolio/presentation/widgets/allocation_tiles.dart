import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/features/portfolio/presentation/bloc/portfolio_cubit.dart';
import 'package:zenit/shared/global_widgets/coin_glyph.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';

class AllocationTiles extends StatelessWidget {
  const AllocationTiles({
    required this.state,
    required this.onSelected,
    super.key,
  });

  static const _columns = 4;

  final PortfolioState state;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final positions = state.positions;
    return SizedBox(
      height: 88.h,
      child: Row(
        children: [
          for (final (index, position) in positions.indexed) ...[
            if (index > 0) SizedBox(width: AppSpacing.sm),
            Expanded(child: _tile(position)),
          ],
          for (var i = positions.length; i < _columns; i++) ...[
            SizedBox(width: AppSpacing.sm),
            const Spacer(),
          ],
        ],
      ),
    );
  }

  Widget _tile(Position position) {
    final isSelected = position.coin.id == state.selectedId;
    final share = state.shareOf(position);
    return Semantics(
      button: true,
      selected: isSelected,
      label: position.coin.name,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onSelected(position.coin.id);
        },
        child: SurfaceBox(
          radius: AppRadius.segment,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            color: isSelected
                ? AppColors.accent
                : AppColors.accent.withValues(alpha: 0),
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CoinGlyph(coinId: position.coin.id, size: 18),
                Text(
                  '${(share * 100).round()}%',
                  style: AppTypography.label.copyWith(color: AppColors.ink),
                ),
                _ShareBar(share: share),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShareBar extends StatelessWidget {
  const _ShareBar({required this.share});

  final double share;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: SizedBox(
        height: 4.h,
        width: double.infinity,
        child: ColoredBox(
          color: AppColors.track,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: share),
            duration: AppDurations.slow,
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value,
              child: const ColoredBox(color: AppColors.flood),
            ),
          ),
        ),
      ),
    );
  }
}
