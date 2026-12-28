import 'dart:async';
import 'dart:math';

import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/core/network/failure.dart';
import 'package:zenit/core/network/request_executor.dart';
import 'package:zenit/features/portfolio/domain/entities/portfolio.dart';
import 'package:zenit/features/portfolio/domain/entities/stake.dart';
import 'package:zenit/features/portfolio/domain/entities/trade_quote.dart';
import 'package:zenit/features/portfolio/domain/entities/trade_record.dart';
import 'package:zenit/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:zenit/shared/entities/coin.dart';

class PortfolioRepositoryImpl implements PortfolioRepository {
  PortfolioRepositoryImpl({Portfolio? initial, DateTime Function()? clock})
    : _portfolio = initial ?? opening,
      _clock = clock ?? DateTime.now;

  static const opening = Portfolio(
    cash: 4250,
    quantities: {'btc': 0.1284, 'eth': 1.62, 'sol': 32, 'gram': 1400},
    costs: {'btc': 5894, 'eth': 2657, 'sol': 1808, 'gram': 1036},
    records: [
      TradeRecord(
        symbol: 'SOL',
        quantity: 3.2,
        orderId: '48213907',
        fromSymbol: 'ETH',
      ),
      TradeRecord(symbol: 'BTC', quantity: 0.0148, orderId: '47960152'),
    ],
  );

  final DateTime Function() _clock;
  final _random = Random();

  final _changes = StreamController<Portfolio>.broadcast();
  Portfolio _portfolio;

  @override
  Stream<Portfolio> get changes => _changes.stream;

  @override
  Future<ApiResult<Portfolio>> load() =>
      RequestExecutor.run(() async => _portfolio);

  @override
  Future<ApiResult<Portfolio>> buy({
    required Coin coin,
    required double amount,
  }) {
    return RequestExecutor.run(() async {
      if (amount <= 0) throw const ValidationFailure('errors.amount');
      if (amount > _portfolio.cash) {
        throw const ValidationFailure('errors.cash');
      }
      final quote = TradeQuote.buy(amount: amount, price: coin.price);
      return _save(
        _portfolio.copyWith(
          cash: _portfolio.cash - amount,
          quantities: {
            ..._portfolio.quantities,
            coin.id: _portfolio.quantityOf(coin.id) + quote.receive,
          },
          costs: {
            ..._portfolio.costs,
            coin.id: _portfolio.costOf(coin.id) + amount,
          },
          records: _recorded(
            TradeRecord(
              symbol: coin.symbol,
              quantity: quote.receive,
              orderId: _orderId(),
            ),
          ),
        ),
      );
    });
  }

  @override
  Future<ApiResult<Portfolio>> sell({
    required Coin coin,
    required double quantity,
  }) {
    return RequestExecutor.run(() async {
      final held = _portfolio.quantityOf(coin.id);
      if (quantity <= 0) throw const ValidationFailure('errors.amount');
      if (quantity > _portfolio.availableOf(coin.id)) {
        throw const ValidationFailure('errors.balance');
      }
      final quote = TradeQuote.sell(amount: quantity * coin.price);
      return _save(
        _portfolio.copyWith(
          cash: _portfolio.cash + quote.receive,
          quantities: {..._portfolio.quantities, coin.id: held - quantity},
          costs: {
            ..._portfolio.costs,
            coin.id: _portfolio.costOf(coin.id) * (1 - quantity / held),
          },
          records: _recorded(
            TradeRecord(
              symbol: TradeRecord.cash,
              quantity: quote.receive,
              orderId: _orderId(),
              fromSymbol: coin.symbol,
            ),
          ),
        ),
      );
    });
  }

  @override
  Future<ApiResult<Portfolio>> swap({
    required Coin from,
    required Coin to,
    required double quantity,
  }) {
    return RequestExecutor.run(() async {
      if (quantity <= 0 || from.id == to.id) {
        throw const ValidationFailure('errors.amount');
      }
      if (quantity > _portfolio.availableOf(from.id)) {
        throw const ValidationFailure('errors.balance');
      }
      final quote = TradeQuote.swap(
        quantity: quantity,
        fromPrice: from.price,
        toPrice: to.price,
      );
      if (quote.receive <= 0) throw const ValidationFailure('errors.amount');
      final movedCost =
          _portfolio.costOf(from.id) *
          quantity /
          _portfolio.quantityOf(from.id);
      return _save(
        _portfolio.copyWith(
          quantities: {
            ..._portfolio.quantities,
            from.id: _portfolio.quantityOf(from.id) - quantity,
            to.id: _portfolio.quantityOf(to.id) + quote.receive,
          },
          costs: {
            ..._portfolio.costs,
            from.id: _portfolio.costOf(from.id) - movedCost,
            to.id: _portfolio.costOf(to.id) + quantity * from.price,
          },
          records: _recorded(
            TradeRecord(
              symbol: to.symbol,
              quantity: quote.receive,
              orderId: _orderId(),
              fromSymbol: from.symbol,
            ),
          ),
        ),
      );
    });
  }

  @override
  Future<ApiResult<Portfolio>> stake({
    required Coin coin,
    required double quantity,
  }) {
    return RequestExecutor.run(() async {
      if (quantity <= 0 || coin.yearlyReward <= 0) {
        throw const ValidationFailure('errors.amount');
      }
      if (quantity > _portfolio.availableOf(coin.id)) {
        throw const ValidationFailure('errors.balance');
      }
      final stake = Stake(
        quantity: quantity,
        yearlyReward: coin.yearlyReward,
        since: _clock(),
      );
      return _save(
        _portfolio.copyWith(stakes: {..._portfolio.stakes, coin.id: stake}),
      );
    });
  }

  @override
  Future<ApiResult<Portfolio>> unstake(Coin coin) {
    return RequestExecutor.run(() async {
      final stake = _portfolio.stakes[coin.id];
      if (stake == null) throw const ValidationFailure('errors.balance');
      return _save(
        _portfolio.copyWith(
          quantities: {
            ..._portfolio.quantities,
            coin.id: _portfolio.quantityOf(coin.id) + stake.rewardAt(_clock()),
          },
          stakes: {..._portfolio.stakes}..remove(coin.id),
        ),
      );
    });
  }

  List<TradeRecord> _recorded(TradeRecord record) => [
    record,
    ..._portfolio.records,
  ];

  String _orderId() => '${10000000 + _random.nextInt(90000000)}';

  Portfolio _save(Portfolio portfolio) {
    _portfolio = portfolio;
    _changes.add(portfolio);
    return portfolio;
  }
}
