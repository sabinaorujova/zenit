import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/core/network/failure.dart';
import 'package:zenit/features/market/domain/usecases/get_coins.dart';
import 'package:zenit/features/portfolio/domain/entities/portfolio.dart';
import 'package:zenit/features/portfolio/domain/usecases/portfolio_usecases.dart';
import 'package:zenit/features/trade/presentation/bloc/swap_cubit.dart';
import 'package:zenit/shared/entities/coin.dart';

class MockGetCoins extends Mock implements GetCoinsUseCase {}

class MockGetPortfolio extends Mock implements GetPortfolioUseCase {}

class MockSwapCoins extends Mock implements SwapCoinsUseCase {}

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
const portfolio = Portfolio(cash: 0, quantities: {'btc': 1});

void main() {
  late MockGetCoins getCoins;
  late MockSwapCoins swapCoins;
  late List<Coin> market;

  setUpAll(() => registerFallbackValue(btc));

  SwapCubit build({Duration quoteLife = const Duration(minutes: 1)}) {
    final getPortfolio = MockGetPortfolio();
    getCoins = MockGetCoins();
    swapCoins = MockSwapCoins();
    market = [btc, eth];
    when(() => getCoins()).thenAnswer((_) async => ApiSuccess(market));
    when(() => getPortfolio())
        .thenAnswer((_) async => const ApiSuccess(portfolio));
    when(
      () => swapCoins(
        from: any(named: 'from'),
        to: any(named: 'to'),
        quantity: any(named: 'quantity'),
      ),
    ).thenAnswer((_) async => const ApiSuccess(portfolio));
    return SwapCubit(
      getCoins: getCoins,
      getPortfolio: getPortfolio,
      swapCoins: swapCoins,
      quoteLife: quoteLife,
      stepTime: Duration.zero,
    );
  }

  blocTest<SwapCubit, SwapState>(
    'finishes after every settlement step',
    build: build,
    act: (cubit) async {
      await cubit.load();
      cubit.shareChanged(1);
      await cubit.confirmed();
    },
    verify: (cubit) {
      expect(cubit.state.stage, SwapStage.done);
      expect(cubit.state.settledSteps, SwapCubit.settlementSteps);
    },
  );

  blocTest<SwapCubit, SwapState>(
    'keeps the quoted rate when the market moves before confirming',
    build: build,
    act: (cubit) async {
      await cubit.load();
      cubit.shareChanged(1);
      market = [btc.at(95), eth];
      await cubit.confirmed();
    },
    verify: (cubit) {
      expect(cubit.state.stage, SwapStage.done);
      verify(() => swapCoins(from: btc, to: eth, quantity: 1)).called(1);
    },
  );

  blocTest<SwapCubit, SwapState>(
    'returns to a fresh quote when the swap is rejected',
    build: build,
    act: (cubit) async {
      await cubit.load();
      cubit.shareChanged(1);
      when(() => swapCoins(from: btc, to: eth, quantity: 1)).thenAnswer(
        (_) async => const ApiFailure(ValidationFailure('errors.balance')),
      );
      await cubit.confirmed();
    },
    verify: (cubit) {
      expect(cubit.state.stage, SwapStage.editing);
      expect(cubit.state.errorKey, 'errors.balance');
      expect(cubit.state.quoteId, 2);
    },
  );

  blocTest<SwapCubit, SwapState>(
    'refreshes an expired quote with the latest price',
    build: () => build(quoteLife: const Duration(milliseconds: 20)),
    act: (cubit) async {
      await cubit.load();
      market = [btc.at(101), eth];
    },
    wait: const Duration(milliseconds: 60),
    verify: (cubit) {
      expect(cubit.state.from?.price, 101);
      expect(cubit.state.quoteId, greaterThan(1));
    },
  );
}
