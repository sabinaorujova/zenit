import 'package:flutter/material.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/features/portfolio/domain/entities/stake.dart';

class RewardCounter extends StatefulWidget {
  const RewardCounter({
    required this.stake,
    required this.symbol,
    required this.style,
    super.key,
  });

  final Stake stake;
  final String symbol;
  final TextStyle style;

  @override
  State<RewardCounter> createState() => _RewardCounterState();
}

class _RewardCounterState extends State<RewardCounter>
    with SingleTickerProviderStateMixin {
  static const _decimals = 9;

  late final _controller = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Text(
        '+${widget.stake.rewardAt(DateTime.now()).toStringAsFixed(_decimals)} ${widget.symbol}',
        style: widget.style,
        maxLines: 1,
      ),
    );
  }
}
