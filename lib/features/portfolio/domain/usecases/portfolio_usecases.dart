import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/features/portfolio/domain/entities/portfolio.dart';
import 'package:zenit/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:zenit/shared/entities/coin.dart';

class GetPortfolioUseCase {
  const GetPortfolioUseCase(this._repository);

  final PortfolioRepository _repository;

  Stream<Portfolio> get changes => _repository.changes;

  Future<ApiResult<Portfolio>> call() => _repository.load();
}

class BuyCoinUseCase {
  const BuyCoinUseCase(this._repository);

  final PortfolioRepository _repository;

  Future<ApiResult<Portfolio>> call({
    required Coin coin,
    required double amount,
  }) {
    return _repository.buy(coin: coin, amount: amount);
  }
}

class SellCoinUseCase {
  const SellCoinUseCase(this._repository);

  final PortfolioRepository _repository;

  Future<ApiResult<Portfolio>> call({
    required Coin coin,
    required double quantity,
  }) {
    return _repository.sell(coin: coin, quantity: quantity);
  }
}

class SwapCoinsUseCase {
  const SwapCoinsUseCase(this._repository);

  final PortfolioRepository _repository;

  Future<ApiResult<Portfolio>> call({
    required Coin from,
    required Coin to,
    required double quantity,
  }) {
    return _repository.swap(from: from, to: to, quantity: quantity);
  }
}

class StakeCoinUseCase {
  const StakeCoinUseCase(this._repository);

  final PortfolioRepository _repository;

  Future<ApiResult<Portfolio>> call({
    required Coin coin,
    required double quantity,
  }) {
    return _repository.stake(coin: coin, quantity: quantity);
  }
}

class UnstakeCoinUseCase {
  const UnstakeCoinUseCase(this._repository);

  final PortfolioRepository _repository;

  Future<ApiResult<Portfolio>> call(Coin coin) => _repository.unstake(coin);
}
