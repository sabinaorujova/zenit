import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/shared/global_widgets/light_painter.dart';

class LitPage extends StatefulWidget {
  const LitPage({required this.child, this.change, super.key});

  final Widget child;
  final double? change;

  static ValueNotifier<double>? pressureOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<_LightScope>()?.pressure;
  }

  @override
  State<LitPage> createState() => _LitPageState();
}

class _LitPageState extends State<LitPage> with SingleTickerProviderStateMixin {
  late final _pressure = ValueNotifier<double>(0)..addListener(_follow);
  late final _glow = AnimationController(vsync: this);
  final _sway = ValueNotifier<double>(0);
  Timer? _drift;

  static const _fullTone = 2.5;

  Color get _tone {
    final strength = ((widget.change ?? 0) / _fullTone).clamp(-1.0, 1.0);
    final target = strength >= 0 ? AppColors.lightUp : AppColors.lightDown;
    return Color.lerp(AppColors.light, target, strength.abs())!;
  }

  void _follow() => _glow.animateTo(
    _pressure.value,
    duration: AppDurations.fast,
    curve: Curves.easeOut,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isMoving =
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);
    if (isMoving == (_drift != null)) return;
    _drift?.cancel();
    _drift = isMoving ? Timer.periodic(AppDurations.swayFrame, _move) : null;
  }

  void _move(Timer _) {
    _sway.value =
        (_sway.value +
            AppDurations.swayFrame.inMicroseconds /
                AppDurations.sway.inMicroseconds) %
        1;
  }

  @override
  void dispose() {
    _drift?.cancel();
    _sway.dispose();
    _glow.dispose();
    _pressure.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: _LightScope(
          pressure: _pressure,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: _tone),
                  duration: AppDurations.slow,
                  builder: (context, tone, _) => CustomPaint(
                    size: Size.infinite,
                    painter: LightPainter(
                      sway: _sway,
                      glow: _glow,
                      tone: tone!,
                    ),
                  ),
                ),
              ),
              widget.child,
            ],
          ),
        ),
      ),
    );
  }
}

class _LightScope extends InheritedWidget {
  const _LightScope({required this.pressure, required super.child});

  final ValueNotifier<double> pressure;

  @override
  bool updateShouldNotify(_LightScope old) => old.pressure != pressure;
}
