import 'package:get_it/get_it.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/features/trade/presentation/bloc/order_cubit.dart';
import 'package:zenit/features/trade/presentation/bloc/swap_cubit.dart';

void initTrade(GetIt sl) {
  sl
    ..registerFactoryParam<OrderCubit, Order, void>(
      (order, _) => OrderCubit(buyCoin: sl(), sellCoin: sl(), order: order),
    )
    ..registerFactory(
      () => SwapCubit(
        getCoins: sl(),
        getPortfolio: sl(),
        swapCoins: sl(),
        quoteLife: AppDurations.quote,
        stepTime: AppDurations.settlement,
      ),
    );
}
