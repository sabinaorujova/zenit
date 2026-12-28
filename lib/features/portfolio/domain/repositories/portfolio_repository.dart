import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/features/portfolio/domain/entities/portfolio.dart';
import 'package:zenit/shared/entities/coin.dart';

abstract interface class PortfolioRepository {
  Stream<Portfolio> get changes;

  Future<ApiResult<Portfolio>> load();

  Future<ApiResult<Portfolio>> buy({
    required Coin coin,
    required double amount,
  });

  Future<ApiResult<Portfolio>> sell({
    required Coin coin,
    required double quantity,
  });

  Future<ApiResult<Portfolio>> stake({
    required Coin coin,
    required double quantity,
  });

  Future<ApiResult<Portfolio>> unstake(Coin coin);

  Future<ApiResult<Portfolio>> swap({
    required Coin from,
    required Coin to,
    required double quantity,
  });
}
