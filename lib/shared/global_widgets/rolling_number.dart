import 'package:flutter/material.dart';
import 'package:zenit/core/theme/app_spacing.dart';

class RollingNumber extends StatelessWidget {
  const RollingNumber(
    this.text, {
    required this.style,
    this.isInstant = false,
    super.key,
  });

  final String text;
  final TextStyle style;
  final bool isInstant;

  @override
  Widget build(BuildContext context) {
    if (isInstant) return Text(text, style: style, maxLines: 1);
    final characters = text.split('');
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < characters.length; i++)
              _Glyph(
                key: ValueKey(characters.length - i),
                character: characters[i],
                style: style,
              ),
          ],
        ),
      ),
    );
  }
}

class _Glyph extends StatelessWidget {
  const _Glyph({required this.character, required this.style, super.key});

  final String character;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final digit = int.tryParse(character);
    if (digit == null) return Text(character, style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: digit.toDouble()),
      duration: AppDurations.medium,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        final lower = value.floor();
        final shift = value - lower;
        return ClipRect(
          child: Stack(
            children: [
              FractionalTranslation(
                translation: Offset(0, -shift),
                child: Text('$lower', style: style),
              ),
              if (shift > 0)
                FractionalTranslation(
                  translation: Offset(0, 1 - shift),
                  child: Text('${lower + 1}', style: style),
                ),
            ],
          ),
        );
      },
    );
  }
}
