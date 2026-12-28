import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:zenit/core/network/api_endpoints.dart';
import 'package:zenit/features/market/data/datasources/market_mock_datasource.dart';
import 'package:zenit/features/market/data/datasources/market_remote_datasource.dart';
import 'package:zenit/features/market/data/datasources/market_remote_datasource_impl.dart';
import 'package:zenit/features/market/data/repositories/market_repository_impl.dart';
import 'package:zenit/features/market/domain/repositories/market_repository.dart';
import 'package:zenit/features/market/domain/usecases/get_coins.dart';
import 'package:zenit/features/market/domain/usecases/get_history.dart';
import 'package:zenit/features/market/domain/usecases/get_order_book.dart';
import 'package:zenit/features/market/domain/usecases/watch_connection.dart';
import 'package:zenit/features/market/domain/usecases/watch_prices.dart';
import 'package:zenit/features/market/presentation/bloc/connection_cubit.dart';

void initMarket(GetIt sl, {required bool mockMode}) {
  const timeout = Duration(seconds: 8);
  sl
    ..registerLazySingleton(
      () => Dio(
        BaseOptions(
          baseUrl: ApiEndpoints.baseUrl,
          connectTimeout: timeout,
          receiveTimeout: timeout,
        ),
      ),
    )
    ..registerLazySingleton<MarketRemoteDatasource>(
      () =>
          mockMode ? MarketMockDatasource() : MarketRemoteDatasourceImpl(sl()),
    )
    ..registerLazySingleton<MarketRepository>(() => MarketRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetCoinsUseCase(sl()))
    ..registerLazySingleton(() => GetHistoryUseCase(sl()))
    ..registerLazySingleton(() => GetOrderBookUseCase(sl()))
    ..registerLazySingleton(() => WatchPricesUseCase(sl()))
    ..registerLazySingleton(() => WatchConnectionUseCase(sl()))
    ..registerFactory(() => ConnectionCubit(watchConnection: sl()));
}
