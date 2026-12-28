import 'package:get_it/get_it.dart';
import 'package:zenit/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:zenit/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:zenit/features/portfolio/domain/usecases/portfolio_usecases.dart';
import 'package:zenit/features/portfolio/presentation/bloc/portfolio_cubit.dart';

void initPortfolio(GetIt sl) {
  sl
    ..registerLazySingleton<PortfolioRepository>(PortfolioRepositoryImpl.new)
    ..registerLazySingleton(() => GetPortfolioUseCase(sl()))
    ..registerLazySingleton(() => BuyCoinUseCase(sl()))
    ..registerLazySingleton(() => SellCoinUseCase(sl()))
    ..registerLazySingleton(() => SwapCoinsUseCase(sl()))
    ..registerLazySingleton(() => StakeCoinUseCase(sl()))
    ..registerLazySingleton(() => UnstakeCoinUseCase(sl()))
    ..registerFactory(
      () => PortfolioCubit(
        getPortfolio: sl(),
        getCoins: sl(),
        getHistory: sl(),
        watchPrices: sl(),
      ),
    );
}
