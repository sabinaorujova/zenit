import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/features/market/domain/repositories/market_repository.dart';
import 'package:zenit/shared/entities/coin.dart';

class GetCoinsUseCase {
  const GetCoinsUseCase(this._repository);

  final MarketRepository _repository;

  Future<ApiResult<List<Coin>>> call() => _repository.coins();
}
