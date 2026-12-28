import 'package:get_it/get_it.dart';
import 'package:zenit/features/staking/presentation/bloc/staking_cubit.dart';
import 'package:zenit/shared/entities/coin.dart';

void initStaking(GetIt sl) {
  sl.registerFactoryParam<StakingCubit, Coin, void>(
    (coin, _) => StakingCubit(
      getPortfolio: sl(),
      stakeCoin: sl(),
      unstakeCoin: sl(),
      coin: coin,
    ),
  );
}
