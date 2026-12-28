import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/core/network/failure.dart';
import 'package:zenit/features/portfolio/domain/entities/portfolio.dart';
import 'package:zenit/features/portfolio/domain/usecases/portfolio_usecases.dart';
import 'package:zenit/features/trade/presentation/bloc/order_cubit.dart';
import 'package:zenit/shared/entities/coin.dart';

class MockBuyCoin extends Mock implements BuyCoinUseCase {}

class MockSellCoin extends Mock implements SellCoinUseCase {}

const coin = Coin(
  id: 'btc',
  name: 'Bitcoin',
  symbol: 'BTC',
  price: 100,
  dayChange: 0,
);

void main() {
  late MockBuyCoin buyCoin;
  late MockSellCoin sellCoin;

  setUp(() {
    buyCoin = MockBuyCoin();
    sellCoin = MockSellCoin();
  });

  OrderCubit build(OrderSide side) => OrderCubit(
    buyCoin: buyCoin,
    sellCoin: sellCoin,
    order: Order(coin: coin, side: side, cash: 50, holding: 0.33333),
  );

  blocTest<OrderCubit, OrderState>(
    'keypad keeps one dot and two decimals',
    build: () => build(OrderSide.buy),
    act: (cubit) => ['.', '5', '.', '5', '9'].forEach(cubit.keyPressed),
    verify: (cubit) => expect(cubit.state.input, '0.55'),
  );

  blocTest<OrderCubit, OrderState>(
    'shows the failure key when the purchase fails',
    build: () {
      when(() => buyCoin(coin: coin, amount: 5)).thenAnswer(
        (_) async => const ApiFailure(ValidationFailure('errors.cash')),
      );
      return build(OrderSide.buy);
    },
    act: (cubit) async {
      cubit.keyPressed('5');
      await cubit.confirmed();
    },
    skip: 1,
    expect: () => const [OrderState(input: '5', errorKey: 'errors.cash')],
  );

  blocTest<OrderCubit, OrderState>(
    'selling everything sends the exact holding',
    build: () {
      when(() => sellCoin(coin: coin, quantity: 0.33333)).thenAnswer(
        (_) async => const ApiSuccess(Portfolio(cash: 0, quantities: {})),
      );
      return build(OrderSide.sell);
    },
    act: (cubit) async {
      cubit.sharePicked(1);
      expect(cubit.canConfirm, isTrue);
      await cubit.confirmed();
    },
    verify: (cubit) {
      expect(cubit.state.input, '33.33');
      expect(cubit.state.isDone, isTrue);
    },
  );

  test('an amount above the limit cannot be confirmed', () {
    final cubit = build(OrderSide.buy)..amountPicked(100);
    addTearDown(cubit.close);

    expect(cubit.canConfirm, isFalse);
  });
}
