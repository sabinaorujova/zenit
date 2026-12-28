import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zenit/core/theme/app_colors.dart';

abstract final class AppTypography {
  static TextStyle _style(
    double size,
    FontWeight weight, {
    Color color = AppColors.ink,
    double tracking = 0,
  }) {
    return GoogleFonts.interTight(
      fontSize: size.sp,
      fontWeight: weight,
      color: color,
      height: 1.2,
      letterSpacing: tracking,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle get balance => _style(50, FontWeight.w400, tracking: -1.4);
  static TextStyle get title => _style(26, FontWeight.w500, tracking: -0.4);
  static TextStyle get amount => _style(26, FontWeight.w400, tracking: -0.4);
  static TextStyle get row => _style(19, FontWeight.w500);
  static TextStyle get rowNote =>
      _style(15, FontWeight.w400, color: AppColors.ink2);
  static TextStyle get action => _style(17, FontWeight.w600);
  static TextStyle get label =>
      _style(14, FontWeight.w500, color: AppColors.ink2);
  static TextStyle get tab => _style(12, FontWeight.w600);
  static TextStyle get key => _style(28, FontWeight.w400);
}
