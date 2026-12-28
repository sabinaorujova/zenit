import 'package:flutter_screenutil/flutter_screenutil.dart';

abstract final class AppSpacing {
  static double get xs => 4.w;
  static double get sm => 8.w;
  static double get md => 12.w;
  static double get lg => 16.w;
  static double get gutter => 20.w;
  static double get xl => 24.w;
  static double get xxl => 32.w;
}

abstract final class AppRadius {
  static double get panel => 28.r;
  static double get segment => 16.r;
  static double get pill => 40.r;
}

abstract final class AppSize {
  static double get action => 60.h;
  static double get tabBar => 72.h;
  static double get tabBarReserve => 112.h;
}

abstract final class AppDurations {
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 420);
  static const stagger = Duration(milliseconds: 60);
  static const expand = Duration(milliseconds: 520);
  static const collapse = Duration(milliseconds: 360);
  static const slow = Duration(milliseconds: 800);
  static const hold = Duration(milliseconds: 1100);
  static const flash = Duration(milliseconds: 900);
  static const shimmer = Duration(milliseconds: 1500);
  static const pulse = Duration(milliseconds: 1800);
  static const replay = Duration(milliseconds: 4500);
  static const quote = Duration(seconds: 15);
  static const settlement = Duration(milliseconds: 900);
  static const banner = Duration(seconds: 6);
  static const orbit = Duration(seconds: 9);
  static const sway = Duration(seconds: 14);
  static const swayFrame = Duration(microseconds: 41667);
  static const success = Duration(milliseconds: 2200);
}
