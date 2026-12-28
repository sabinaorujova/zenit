import 'package:equatable/equatable.dart';

class OrderBook extends Equatable {
  const OrderBook({
    required this.bids,
    required this.asks,
    required this.lowest,
    required this.highest,
  });

  static const levels = 12;

  final List<double> bids;
  final List<double> asks;
  final double lowest;
  final double highest;

  List<double> get bidDepth => _depth(bids);

  List<double> get askDepth => _depth(asks);

  double get buyerShare {
    final bought = bidDepth.lastOrNull ?? 0;
    final offered = askDepth.lastOrNull ?? 0;
    return bought + offered == 0 ? 0.5 : bought / (bought + offered);
  }

  static List<double> _depth(List<double> sizes) {
    var total = 0.0;
    return [for (final size in sizes) total += size];
  }

  @override
  List<Object?> get props => [bids, asks, lowest, highest];
}
