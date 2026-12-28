import 'package:equatable/equatable.dart';
import 'package:zenit/shared/entities/coin.dart';

class PriceAlert extends Equatable {
  const PriceAlert({required this.coin, required this.target});

  final Coin coin;
  final double target;

  bool isReachedAt(double price) =>
      target >= coin.price ? price >= target : price <= target;

  @override
  List<Object?> get props => [coin, target];
}
