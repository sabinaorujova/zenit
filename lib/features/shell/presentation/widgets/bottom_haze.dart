import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_colors.dart';

class BottomHaze extends StatelessWidget {
  const BottomHaze({super.key});

  static const _layers = [(150.0, 1.0), (132.0, 2.2), (112.0, 4.5)];

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        height: 170.h,
        child: BackdropGroup(
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              for (final (height, sigma) in _layers)
                ClipRect(
                  child: BackdropFilter.grouped(
                    filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                    child: SizedBox(height: height.h, width: double.infinity),
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.bg.withValues(alpha: 0),
                      AppColors.bg.withValues(alpha: 0.85),
                    ],
                  ),
                ),
                child: const SizedBox.expand(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
