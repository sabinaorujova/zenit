import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/features/market/domain/entities/order_book.dart';
import 'package:zenit/features/market/domain/repositories/market_repository.dart';

class GetOrderBookUseCase {
  const GetOrderBookUseCase(this._repository);

  final MarketRepository _repository;

  Future<ApiResult<OrderBook>> call(String coinId) =>
      _repository.orderBook(coinId);
}
