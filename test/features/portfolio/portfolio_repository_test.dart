import 'package:flutter_test/flutter_test.dart';
import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:zenit/features/portfolio/domain/entities/portfolio.dart';
import 'package:zenit/shared/entities/coin.dart';

const btc = Coin(
  id: 'btc',
  name: 'Bitcoin',
  symbol: 'BTC',
  price: 100,
  dayChange: 0,
);
const eth = Coin(
  id: 'eth',
  name: 'Ethereum',
  symbol: 'ETH',
  price: 50,
  dayChange: 0,
);

void main() {
  late PortfolioRepositoryImpl repository;

  setUp(
    () => repository = PortfolioRepositoryImpl(
      initial: const Portfolio(cash: 200, quantities: {'btc': 1}),
    ),
  );

  Portfolio data(ApiResult<Portfolio> result) =>
      (result as ApiSuccess<Portfolio>).data;

  String error(ApiResult<Portfolio> result) =>
      (result as ApiFailure<Portfolio>).failure.messageKey;

  test('buy takes cash and adds the quantity after the fee', () async {
    final portfolio = data(await repository.buy(coin: btc, amount: 100));

    expect(portfolio.cash, 100);
    expect(portfolio.quantityOf('btc'), closeTo(1.995, 1e-9));
  });

  test('buy fails when cash is not enough', () async {
    expect(error(await repository.buy(coin: btc, amount: 500)), 'errors.cash');
  });

  test('swap moves value between coins', () async {
    final portfolio = data(
      await repository.swap(from: btc, to: eth, quantity: 0.5),
    );

    expect(portfolio.quantityOf('btc'), 0.5);
    expect(portfolio.quantityOf('eth'), closeTo(0.995, 1e-9));
  });

  test('swap fails above the balance', () async {
    expect(
      error(await repository.swap(from: btc, to: eth, quantity: 2)),
      'errors.balance',
    );
  });

  test('costs follow the coins and every trade is recorded', () async {
    await repository.buy(coin: btc, amount: 100);
    final portfolio = data(
      await repository.swap(from: btc, to: eth, quantity: 0.9975),
    );

    expect(portfolio.costOf('btc'), closeTo(50, 1e-9));
    expect(portfolio.costOf('eth'), closeTo(99.75, 1e-9));
    expect(portfolio.records.map((record) => record.symbol), ['ETH', 'BTC']);
  });

  test('sell returns cash after the fee and lowers the cost', () async {
    await repository.buy(coin: btc, amount: 100);
    final portfolio = data(await repository.sell(coin: btc, quantity: 0.9975));

    expect(portfolio.cash, closeTo(199.25125, 1e-9));
    expect(portfolio.costOf('btc'), closeTo(50, 1e-9));
    expect(portfolio.records.first.fromSymbol, 'BTC');
  });

  test('sell fails above the balance', () async {
    expect(
      error(await repository.sell(coin: btc, quantity: 2)),
      'errors.balance',
    );
  });

  test('staked coins are locked and come back with the reward', () async {
    const coin = Coin(
      id: 'btc',
      name: 'Bitcoin',
      symbol: 'BTC',
      price: 100,
      dayChange: 0,
      yearlyReward: 10,
    );
    var now = DateTime(2026);
    final repository = PortfolioRepositoryImpl(
      initial: const Portfolio(cash: 0, quantities: {'btc': 1}),
      clock: () => now,
    );

    await repository.stake(coin: coin, quantity: 0.6);
    expect(
      error(await repository.sell(coin: coin, quantity: 0.5)),
      'errors.balance',
    );
    now = now.add(const Duration(days: 365));
    final portfolio = data(await repository.unstake(coin));
    expect(portfolio.quantityOf('btc'), closeTo(1.06, 1e-9));
    expect(portfolio.stakes, isEmpty);
  });

  test('a coin without a reward cannot be staked', () async {
    expect(
      error(await repository.stake(coin: btc, quantity: 0.5)),
      'errors.amount',
    );
  });
}
