import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zenit/features/alerts/presentation/bloc/alerts_cubit.dart';
import 'package:zenit/features/market/domain/usecases/watch_prices.dart';
import 'package:zenit/shared/entities/coin.dart';

class MockWatchPrices extends Mock implements WatchPricesUseCase {}

const btc = Coin(
  id: 'btc',
  name: 'Bitcoin',
  symbol: 'BTC',
  price: 100,
  dayChange: 0,
);

void main() {
  late StreamController<List<Coin>> prices;

  setUp(() => prices = StreamController.broadcast());

  AlertsCubit build({Duration bannerLife = const Duration(minutes: 1)}) {
    final watchPrices = MockWatchPrices();
    when(() => watchPrices()).thenAnswer((_) => prices.stream);
    return AlertsCubit(watchPrices: watchPrices, bannerLife: bannerLife);
  }

  blocTest<AlertsCubit, AlertsState>(
    'waits until the price rises to the target',
    build: build,
    act: (cubit) async {
      cubit.placed(btc, 110);
      prices.add([btc.at(109)]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.reached, isNull);
      prices.add([btc.at(111)]);
    },
    verify: (cubit) {
      expect(cubit.state.reached?.target, 110);
      expect(cubit.state.alerts, isEmpty);
    },
  );

  blocTest<AlertsCubit, AlertsState>(
    'fires when the price falls to a lower target',
    build: build,
    act: (cubit) {
      cubit.placed(btc, 90);
      prices.add([btc.at(89)]);
    },
    verify: (cubit) => expect(cubit.state.reached?.target, 90),
  );

  blocTest<AlertsCubit, AlertsState>(
    'stays quiet after the alert is removed',
    build: build,
    act: (cubit) {
      cubit
        ..placed(btc, 90)
        ..removed('btc');
      prices.add([btc.at(80)]);
    },
    verify: (cubit) => expect(cubit.state, const AlertsState()),
  );

  blocTest<AlertsCubit, AlertsState>(
    'hides the banner after its time',
    build: () => build(bannerLife: const Duration(milliseconds: 10)),
    act: (cubit) {
      cubit.placed(btc, 90);
      prices.add([btc.at(80)]);
    },
    wait: const Duration(milliseconds: 40),
    verify: (cubit) => expect(cubit.state.reached, isNull),
  );
}
