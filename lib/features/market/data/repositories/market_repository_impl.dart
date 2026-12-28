import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/core/network/request_executor.dart';
import 'package:zenit/features/market/data/datasources/market_remote_datasource.dart';
import 'package:zenit/features/market/domain/entities/order_book.dart';
import 'package:zenit/features/market/domain/repositories/market_repository.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/entities/price_range.dart';

class MarketRepositoryImpl implements MarketRepository {
  const MarketRepositoryImpl(this._datasource);

  final MarketRemoteDatasource _datasource;

  @override
  Stream<List<Coin>> get prices => _datasource.prices;

  @override
  Stream<bool> get connection => _datasource.connection;

  @override
  Future<ApiResult<List<Coin>>> coins() =>
      RequestExecutor.run(_datasource.coins);

  @override
  Future<ApiResult<OrderBook>> orderBook(String coinId) =>
      RequestExecutor.run(() => _datasource.orderBook(coinId));

  @override
  Future<ApiResult<List<double>>> history(String coinId, PriceRange range) {
    return RequestExecutor.run(() => _datasource.history(coinId, range));
  }
}
