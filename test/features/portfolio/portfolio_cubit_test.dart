import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/core/network/failure.dart';
import 'package:zenit/features/market/domain/usecases/get_coins.dart';
import 'package:zenit/features/market/domain/usecases/get_history.dart';
import 'package:zenit/features/market/domain/usecases/watch_prices.dart';
import 'package:zenit/features/portfolio/domain/entities/portfolio.dart';
import 'package:zenit/features/portfolio/domain/usecases/portfolio_usecases.dart';
import 'package:zenit/features/portfolio/presentation/bloc/portfolio_cubit.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/entities/price_range.dart';

class MockGetCoins extends Mock implements GetCoinsUseCase {}

class MockGetHistory extends Mock implements GetHistoryUseCase {}

class MockWatchPrices extends Mock implements WatchPricesUseCase {}

class MockGetPortfolio extends Mock implements GetPortfolioUseCase {}

const btc = Coin(
  id: 'btc',
  name: 'Bitcoin',
  symbol: 'BTC',
  price: 100,
  dayChange: 0,
);
const xrp = Coin(id: 'xrp', name: 'XRP', symbol: 'XRP', price: 1, dayChange: 0);

void main() {
  late StreamController<List<Coin>> prices;
  late MockGetCoins getCoins;

  setUp(() {
    prices = StreamController.broadcast();
    getCoins = MockGetCoins();
    when(() => getCoins())
        .thenAnswer((_) async => const ApiSuccess([btc, xrp]));
  });

  PortfolioCubit build() {
    final getHistory = MockGetHistory();
    final watchPrices = MockWatchPrices();
    final getPortfolio = MockGetPortfolio();
    when(() => getHistory(any(), PriceRange.day))
        .thenAnswer((_) async => const ApiSuccess([90, 100]));
    when(() => watchPrices()).thenAnswer((_) => prices.stream);
    when(() => getPortfolio.changes).thenAnswer((_) => const Stream.empty());
    when(() => getPortfolio()).thenAnswer(
      (_) async => const ApiSuccess(
        Portfolio(cash: 10, quantities: {'btc': 2}, costs: {'btc': 160}),
      ),
    );
    return PortfolioCubit(
      getPortfolio: getPortfolio,
      getCoins: getCoins,
      getHistory: getHistory,
      watchPrices: watchPrices,
    );
  }

  setUpAll(() => registerFallbackValue(PriceRange.day));

  blocTest<PortfolioCubit, PortfolioState>(
    'a price tick moves the total, the profit and the trend',
    build: build,
    act: (cubit) async {
      await cubit.load();
      prices.add([btc.at(110), xrp]);
    },
    verify: (cubit) {
      expect(cubit.state.total, closeTo(230, 1e-9));
      expect(cubit.state.profit, closeTo(60, 1e-9));
      expect(cubit.state.dayChange, closeTo(10, 1e-9));
      expect(cubit.state.trends['btc'], [90, closeTo(110, 1e-9)]);
    },
  );

  blocTest<PortfolioCubit, PortfolioState>(
    'the market shows coins that are not owned',
    build: build,
    act: (cubit) async {
      await cubit.load();
      cubit.viewPicked(PortfolioView.market);
    },
    verify: (cubit) {
      expect(cubit.state.positions.length, 1);
      expect(cubit.state.visible.map((position) => position.quantity), [2, 0]);
    },
  );

  blocTest<PortfolioCubit, PortfolioState>(
    'keeps the failure key when coins cannot load',
    build: () {
      when(() => getCoins()).thenAnswer(
        (_) async => const ApiFailure(ValidationFailure('errors.unknown')),
      );
      return build();
    },
    act: (cubit) => cubit.load(),
    verify: (cubit) => expect(cubit.state.errorKey, 'errors.unknown'),
  );

  blocTest<PortfolioCubit, PortfolioState>(
    'recovers when prices arrive after a failed start',
    build: () {
      when(() => getCoins())
          .thenAnswer((_) async => const ApiFailure(NetworkFailure()));
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      expect(cubit.state.isLoading, isTrue);
      prices.add([btc, xrp]);
    },
    wait: const Duration(milliseconds: 10),
    verify: (cubit) {
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.total, 210);
      expect(cubit.state.trends.length, 2);
    },
  );
}
