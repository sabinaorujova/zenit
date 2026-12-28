import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/features/market/domain/entities/order_book.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/entities/price_range.dart';

abstract interface class MarketRepository {
  Stream<List<Coin>> get prices;

  Stream<bool> get connection;

  Future<ApiResult<List<Coin>>> coins();

  Future<ApiResult<OrderBook>> orderBook(String coinId);

  Future<ApiResult<List<double>>> history(String coinId, PriceRange range);
}
