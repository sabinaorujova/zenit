import 'package:zenit/features/market/domain/entities/order_book.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/entities/price_range.dart';

abstract interface class MarketRemoteDatasource {
  Stream<List<Coin>> get prices;

  Stream<bool> get connection;

  Future<List<Coin>> coins();

  Future<OrderBook> orderBook(String coinId);

  Future<List<double>> history(String coinId, PriceRange range);
}
