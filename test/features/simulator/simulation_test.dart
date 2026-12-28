import 'package:flutter_test/flutter_test.dart';
import 'package:zenit/features/simulator/domain/entities/simulation.dart';

void main() {
  final history = List<double>.generate(13, (i) => 100.0 + i * 10);

  test('a full year starts at the first price', () {
    final simulation = Simulation.from(
      history: history,
      amount: 100,
      months: 12,
    );

    expect(simulation.result, closeTo(220, 1e-9));
    expect(simulation.change, closeTo(120, 1e-9));
  });

  test('a shorter period starts later', () {
    final simulation = Simulation.from(
      history: history,
      amount: 100,
      months: 6,
    );

    expect(simulation.values.length, 7);
    expect(simulation.result, closeTo(137.5, 1e-9));
  });

  test('empty history keeps the amount', () {
    expect(
      Simulation.from(history: const [], amount: 100, months: 3).result,
      100,
    );
  });

  test('buying every month counts each deposit', () {
    final simulation = Simulation.from(
      history: history,
      amount: 100,
      months: 12,
      strategy: Strategy.monthly,
    );

    expect(simulation.purchases.length, 12);
    expect(simulation.invested, 1200);
    expect(simulation.deposits.first, 100);
    expect(simulation.change, lessThan(120));
  });

  test('the largest fall runs from the peak to the lowest price after it', () {
    final simulation = Simulation.from(
      history: const [100, 200, 150, 100, 180],
      amount: 100,
      months: 12,
    );

    expect(simulation.drawdown, closeTo(-50, 1e-9));
    expect(simulation.fall, (1, 3));
  });
}
