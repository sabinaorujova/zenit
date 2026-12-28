import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/core/network/failure.dart';
import 'package:zenit/features/portfolio/domain/entities/portfolio.dart';
import 'package:zenit/features/portfolio/domain/entities/stake.dart';
import 'package:zenit/features/portfolio/domain/usecases/portfolio_usecases.dart';
import 'package:zenit/features/staking/presentation/bloc/staking_cubit.dart';
import 'package:zenit/shared/entities/coin.dart';

class MockGetPortfolio extends Mock implements GetPortfolioUseCase {}

class MockStakeCoin extends Mock implements StakeCoinUseCase {}

class MockUnstakeCoin extends Mock implements UnstakeCoinUseCase {}

const sol = Coin(
  id: 'sol',
  name: 'Solana',
  symbol: 'SOL',
  price: 100,
  dayChange: 0,
  yearlyReward: 6,
);
const portfolio = Portfolio(cash: 0, quantities: {'sol': 10});

void main() {
  late MockStakeCoin stakeCoin;
  final stake = Stake(quantity: 4, yearlyReward: 6, since: DateTime(2026));

  StakingCubit build() {
    final getPortfolio = MockGetPortfolio();
    when(() => getPortfolio())
        .thenAnswer((_) async => const ApiSuccess(portfolio));
    return StakingCubit(
      getPortfolio: getPortfolio,
      stakeCoin: stakeCoin,
      unstakeCoin: MockUnstakeCoin(),
      coin: sol,
    );
  }

  setUp(() => stakeCoin = MockStakeCoin());

  blocTest<StakingCubit, StakingState>(
    'stakes the picked share of the available coins',
    build: () {
      when(() => stakeCoin(coin: sol, quantity: 4)).thenAnswer(
        (_) async => ApiSuccess(portfolio.copyWith(stakes: {'sol': stake})),
      );
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      cubit.shareChanged(0.4);
      await cubit.confirmed();
    },
    verify: (cubit) {
      expect(cubit.state.stake, stake);
      expect(cubit.state.available, 6);
    },
  );

  blocTest<StakingCubit, StakingState>(
    'keeps the failure key when staking fails',
    build: () {
      when(() => stakeCoin(coin: sol, quantity: 5)).thenAnswer(
        (_) async => const ApiFailure(ValidationFailure('errors.balance')),
      );
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.confirmed();
    },
    verify: (cubit) => expect(cubit.state.errorKey, 'errors.balance'),
  );
}
