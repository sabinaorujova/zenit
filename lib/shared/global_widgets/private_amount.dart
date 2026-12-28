import 'package:flutter/material.dart';
import 'package:zenit/shared/global_widgets/cipher_text.dart';
import 'package:zenit/shared/global_widgets/rolling_number.dart';

class PrivateAmount extends StatelessWidget {
  const PrivateAmount(
    this.text, {
    required this.isHidden,
    required this.style,
    this.mask = r'$••••••',
    super.key,
  });

  final String text;
  final bool isHidden;
  final TextStyle style;
  final String mask;

  @override
  Widget build(BuildContext context) {
    return CipherText(
      isHidden ? mask : text,
      style: style,
      seal: isHidden,
      settled: isHidden ? null : RollingNumber(text, style: style),
    );
  }
}
