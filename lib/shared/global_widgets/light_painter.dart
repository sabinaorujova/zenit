import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zenit/core/theme/app_colors.dart';

typedef _Ray = ({double angle, double width, double strength, int pulse});
typedef _Mote = ({double angle, double distance, double size, double phase});

class LightPainter extends CustomPainter {
  LightPainter({required this.sway, required this.glow, required this.tone})
    : super(repaint: Listenable.merge([sway, glow]));

  final ValueListenable<double> sway;
  final Animation<double> glow;
  final Color tone;

  static const _softScale = 0.5;
  static const _samples = 96;
  static const _moteCount = 34;

  static const List<_Ray> _rays = [
    (angle: 0.80, width: 0.050, strength: 0.42, pulse: 1),
    (angle: 1.06, width: 0.085, strength: 0.80, pulse: 2),
    (angle: 1.27, width: 0.028, strength: 0.50, pulse: 3),
    (angle: 1.50, width: 0.060, strength: 0.62, pulse: 1),
    (angle: 1.79, width: 0.110, strength: 0.95, pulse: 2),
    (angle: 2.06, width: 0.030, strength: 0.55, pulse: 1),
    (angle: 2.36, width: 0.060, strength: 0.45, pulse: 3),
  ];

  static final List<_Mote> _motes = () {
    final random = Random(11);
    return [
      for (var i = 0; i < _moteCount; i++)
        (
          angle: 0.75 + random.nextDouble() * 1.65,
          distance: 0.25 + random.nextDouble() * 0.7,
          size: 0.5 + random.nextDouble() * 0.9,
          phase: random.nextDouble() * 2 * pi,
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final source = Offset(size.width / 2, -size.width * 0.24);
    final reach = size.height * (0.78 + glow.value * 0.4);
    final light = _bake(size, (soft) {
      soft.drawRect(area, Paint()..color = AppColors.bg);
      _paintRays(soft, area, source, reach);
      _paintAir(soft, area, source, reach);
      _paintSource(soft, area, size);
    });
    canvas.drawImageRect(
      light,
      Offset.zero & Size(light.width.toDouble(), light.height.toDouble()),
      area,
      Paint()..filterQuality = FilterQuality.medium,
    );
    light.dispose();
    _paintMotes(canvas, source, reach);
  }

  ui.Image _bake(Size size, ValueChanged<Canvas> draw) {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder)..scale(_softScale));
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (size.width * _softScale).ceil(),
      (size.height * _softScale).ceil(),
    );
    picture.dispose();
    return image;
  }

  double get _phase => sway.value * 2 * pi;

  double _lightAt(double angle) {
    var light = 0.0;
    for (final (index, ray) in _rays.indexed) {
      final center = ray.angle + sin(_phase + index * 1.9) * 0.035;
      final offset = (angle - center) / ray.width;
      final breath = 0.82 + 0.18 * sin(_phase * ray.pulse + index * 2.3);
      light += exp(-offset * offset / 2) * ray.strength * breath;
    }
    return min(1, light);
  }

  void _paintAir(Canvas canvas, Rect area, Offset source, double reach) {
    final depth = Color.lerp(tone, AppColors.accent, 0.65)!;
    canvas.drawRect(
      area,
      Paint()
        ..shader = ui.Gradient.radial(
          source,
          reach * 0.95,
          [
            depth.withValues(alpha: 0.26 + glow.value * 0.3),
            depth.withValues(alpha: 0.07 + glow.value * 0.2),
            depth.withValues(alpha: 0),
          ],
          const [0, 0.48, 1],
        ),
    );
  }

  void _paintRays(Canvas canvas, Rect area, Offset source, double reach) {
    final force = 0.5 + glow.value * 0.4;
    final stops = [for (var i = 0; i <= _samples; i++) i / _samples];
    canvas
      ..drawRect(
        area,
        Paint()
          ..shader = ui.Gradient.sweep(
            source,
            [
              for (final stop in stops)
                tone.withValues(alpha: _lightAt(stop * pi) * force),
            ],
            stops,
            TileMode.clamp,
            0,
            pi,
          ),
      )
      ..drawRect(
        area,
        Paint()
          ..shader = ui.Gradient.radial(
            source,
            reach,
            [
              for (final dark in const [0.0, 0.3, 0.75, 1.0])
                AppColors.bg.withValues(alpha: dark),
            ],
            const [0.1, 0.35, 0.68, 1],
          ),
      );
  }

  void _paintSource(Canvas canvas, Rect area, Size size) {
    canvas
      ..save()
      ..translate(size.width / 2, 0)
      ..scale(1, 0.3)
      ..drawCircle(
        Offset.zero,
        size.width * 0.62,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            size.width * 0.62,
            [
              AppColors.flood.withValues(alpha: 0.46 + glow.value * 0.4),
              tone.withValues(alpha: 0.2 + glow.value * 0.2),
              tone.withValues(alpha: 0),
            ],
            const [0, 0.42, 1],
          ),
      )
      ..restore();
  }

  void _paintMotes(Canvas canvas, Offset source, double reach) {
    for (final mote in _motes) {
      final drift = Offset(
        sin(_phase + mote.phase) * 9,
        cos(_phase + mote.phase * 2) * 14,
      );
      final angle = mote.angle;
      final fade = 1 - mote.distance;
      final twinkle = 0.65 + 0.35 * sin(_phase * 2 + mote.phase);
      final alpha =
          _lightAt(angle) * sqrt(fade) * twinkle * (0.6 + glow.value * 0.4);
      canvas.drawCircle(
        source +
            Offset(cos(angle), sin(angle)) * (mote.distance * reach) +
            drift,
        mote.size,
        Paint()..color = AppColors.flood.withValues(alpha: min(1, alpha)),
      );
    }
  }

  @override
  bool shouldRepaint(LightPainter old) =>
      old.sway != sway || old.glow != glow || old.tone != tone;
}
