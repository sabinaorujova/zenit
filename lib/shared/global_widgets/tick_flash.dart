import 'package:flutter/material.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';

class TickFlash extends StatefulWidget {
  const TickFlash({required this.value, required this.builder, super.key});

  final double value;
  final Widget Function(Color color) builder;

  @override
  State<TickFlash> createState() => _TickFlashState();
}

class _TickFlashState extends State<TickFlash>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppDurations.flash,
    value: 1,
  );
  Color _tint = AppColors.ink;

  @override
  void didUpdateWidget(TickFlash old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value) return;
    _tint = widget.value > old.value ? AppColors.gain : AppColors.loss;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) =>
          widget.builder(Color.lerp(_tint, AppColors.ink, _controller.value)!),
    );
  }
}
