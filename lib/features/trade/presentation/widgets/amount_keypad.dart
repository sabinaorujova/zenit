import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_typography.dart';

class AmountKeypad extends StatelessWidget {
  const AmountKeypad({required this.onKey, required this.onErase, super.key});

  final ValueChanged<String> onKey;
  final VoidCallback onErase;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['.', '0', '<'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final row in _rows)
          Row(
            children: [
              for (final key in row)
                Expanded(
                  child: InkResponse(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      key == '<' ? onErase() : onKey(key);
                    },
                    child: SizedBox(
                      height: 56.h,
                      child: Center(
                        child: key == '<'
                            ? const Icon(Icons.backspace_outlined)
                            : Text(key, style: AppTypography.key),
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
