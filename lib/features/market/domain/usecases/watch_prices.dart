import 'package:zenit/features/market/domain/repositories/market_repository.dart';
import 'package:zenit/shared/entities/coin.dart';

class WatchPricesUseCase {
  const WatchPricesUseCase(this._repository);

  final MarketRepository _repository;

  Stream<List<Coin>> call() => _repository.prices;
}
