import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';
import 'package:zenit/shared/global_widgets/lit_page.dart';

class HoldButton extends StatefulWidget {
  const HoldButton({
    required this.label,
    required this.onConfirmed,
    this.isEnabled = true,
    super.key,
  });

  final String label;
  final VoidCallback onConfirmed;
  final bool isEnabled;

  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton>
    with SingleTickerProviderStateMixin {
  late final _controller =
      AnimationController(vsync: this, duration: AppDurations.hold)
        ..addStatusListener(_onStatus)
        ..addListener(_reportPressure);
  ValueNotifier<double>? _pressure;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pressure = LitPage.pressureOf(context);
  }

  @override
  void deactivate() {
    _pressure?.value = 0;
    super.deactivate();
  }

  void _reportPressure() => _pressure?.value = _controller.value;

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    HapticFeedback.heavyImpact();
    widget.onConfirmed();
    _controller.reverse();
  }

  void _press() {
    if (!widget.isEnabled) return;
    HapticFeedback.lightImpact();
    _controller.forward();
  }

  void _release() {
    if (mounted && !_controller.isCompleted) _controller.reverse();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: widget.isEnabled,
      label: widget.label,
      onLongPress: widget.isEnabled ? widget.onConfirmed : null,
      child: Listener(
        onPointerDown: (_) => _press(),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: AnimatedOpacity(
          duration: AppDurations.fast,
          opacity: widget.isEnabled ? 1 : 0.4,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => _face(_controller.value),
          ),
        ),
      ),
    );
  }

  Widget _face(double progress) {
    return SizedBox(
      height: AppSize.action,
      width: double.infinity,
      child: SurfaceBox(
        radius: AppRadius.pill,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: const ColoredBox(color: AppColors.accent),
              ),
            ),
            Text(widget.label, style: AppTypography.action),
          ],
        ),
      ),
    );
  }
}
