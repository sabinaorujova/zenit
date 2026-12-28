import 'package:equatable/equatable.dart';

class Coin extends Equatable {
  const Coin({
    required this.id,
    required this.name,
    required this.symbol,
    required this.price,
    required this.dayChange,
    this.yearlyReward = 0,
  });

  final String id;
  final String name;
  final String symbol;
  final double price;
  final double dayChange;
  final double yearlyReward;

  double get openPrice => price / (1 + dayChange / 100);

  Coin at(double newPrice) {
    return Coin(
      id: id,
      name: name,
      symbol: symbol,
      price: newPrice,
      dayChange: (newPrice / openPrice - 1) * 100,
      yearlyReward: yearlyReward,
    );
  }

  @override
  List<Object?> get props => [id, name, symbol, price, dayChange, yearlyReward];
}
