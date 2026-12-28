import 'package:get_it/get_it.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/features/alerts/presentation/bloc/alerts_cubit.dart';

void initAlerts(GetIt sl) {
  sl.registerFactory(
    () => AlertsCubit(watchPrices: sl(), bannerLife: AppDurations.banner),
  );
}
