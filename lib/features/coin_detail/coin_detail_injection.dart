import 'package:get_it/get_it.dart';
import 'package:zenit/features/coin_detail/presentation/bloc/coin_detail_cubit.dart';
import 'package:zenit/shared/entities/coin.dart';

void initCoinDetail(GetIt sl) {
  sl.registerFactoryParam<CoinDetailCubit, Coin, void>(
    (coin, _) => CoinDetailCubit(
      getHistory: sl(),
      getOrderBook: sl(),
      watchPrices: sl(),
      coin: coin,
    ),
  );
}
