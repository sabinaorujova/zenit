import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/features/market/domain/repositories/market_repository.dart';
import 'package:zenit/shared/entities/price_range.dart';

class GetHistoryUseCase {
  const GetHistoryUseCase(this._repository);

  final MarketRepository _repository;

  Future<ApiResult<List<double>>> call(String coinId, PriceRange range) =>
      _repository.history(coinId, range);
}
