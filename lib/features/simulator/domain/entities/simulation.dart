import 'package:equatable/equatable.dart';

enum Strategy { once, monthly }

class Simulation extends Equatable {
  const Simulation({
    required this.values,
    required this.deposits,
    this.purchases = const [],
    this.drawdown = 0,
    this.fall = (0, 0),
  });

  factory Simulation.from({
    required List<double> history,
    required double amount,
    required int months,
    Strategy strategy = Strategy.once,
  }) {
    if (history.isEmpty) {
      return Simulation(values: const [], deposits: [amount]);
    }
    final last = history.length - 1;
    final prices = history.sublist(last - (last * months / 12).round());
    final purchases = switch (strategy) {
      Strategy.once => [0],
      Strategy.monthly => [
        for (var i = 0; i < months; i++)
          (i * (prices.length - 1) / months).round(),
      ],
    };
    var units = 0.0;
    var deposited = 0.0;
    final values = <double>[];
    final deposits = <double>[];
    for (final (index, price) in prices.indexed) {
      final bought =
          purchases.where((purchase) => purchase == index).length * amount;
      units += bought / price;
      deposited += bought;
      values.add(units * price);
      deposits.add(deposited);
    }
    final (drawdown, fall) = _largestFall(prices);
    return Simulation(
      values: values,
      deposits: deposits,
      purchases: purchases,
      drawdown: drawdown,
      fall: fall,
    );
  }

  final List<double> values;
  final List<double> deposits;
  final List<int> purchases;
  final double drawdown;
  final (int, int) fall;

  double get invested => deposits.last;

  double get result => valueAt(null);

  double get change => changeAt(null);

  double valueAt(int? index) =>
      values.isEmpty ? invested : values[index ?? values.length - 1];

  double changeAt(int? index) {
    final deposited = deposits[index ?? deposits.length - 1];
    return deposited == 0 ? 0 : (valueAt(index) / deposited - 1) * 100;
  }

  static (double, (int, int)) _largestFall(List<double> prices) {
    var peak = 0;
    var worst = 0.0;
    var fall = (0, 0);
    for (final (index, price) in prices.indexed) {
      if (price > prices[peak]) peak = index;
      final drop = (price / prices[peak] - 1) * 100;
      if (drop < worst) {
        worst = drop;
        fall = (peak, index);
      }
    }
    return (worst, fall);
  }

  @override
  List<Object?> get props => [values, deposits, purchases, drawdown, fall];
}
