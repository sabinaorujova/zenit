import 'dart:math';

import 'package:flutter/material.dart';
import 'package:zenit/core/theme/app_spacing.dart';

class CipherText extends StatefulWidget {
  const CipherText(
    this.text, {
    required this.style,
    required this.seal,
    this.isScrambling = false,
    this.settled,
    super.key,
  });

  final String text;
  final TextStyle style;
  final Object seal;
  final bool isScrambling;
  final Widget? settled;

  @override
  State<CipherText> createState() => _CipherTextState();
}

class _CipherTextState extends State<CipherText>
    with SingleTickerProviderStateMixin {
  static const _frames = 14;
  static const _alphabet = '0123456789';

  late final _controller = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    if (widget.isScrambling) _controller.repeat();
  }

  @override
  void didUpdateWidget(CipherText old) {
    super.didUpdateWidget(old);
    if (old.seal == widget.seal && old.isScrambling == widget.isScrambling) {
      return;
    }
    widget.isScrambling ? _controller.repeat() : _controller.forward(from: 0);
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
      builder: (context, _) {
        final settled = widget.settled;
        if (_controller.isCompleted && settled != null) return settled;
        return ExcludeSemantics(
          child: Text(_frame(), style: widget.style, maxLines: 1),
        );
      },
    );
  }

  String _frame() {
    if (_controller.isCompleted) return widget.text;
    final random = Random((_controller.value * _frames).floor());
    final solved = widget.isScrambling
        ? 0
        : (_controller.value * widget.text.length).floor();
    return [
      for (final (index, character) in widget.text.split('').indexed)
        index < solved || r'$,.'.contains(character)
            ? character
            : _alphabet[random.nextInt(_alphabet.length)],
    ].join();
  }
}
