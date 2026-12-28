import 'package:flutter/material.dart';
import 'package:zenit/core/theme/app_colors.dart';

abstract final class AppTheme {
  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.accent,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      surface: AppColors.bg,
    ),
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
  );
}
