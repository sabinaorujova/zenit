import 'dart:math';

import 'package:zenit/features/market/domain/entities/order_book.dart';

typedef _Level = (double price, double size);

class OrderBookModel extends OrderBook {
  const OrderBookModel({
    required super.bids,
    required super.asks,
    required super.lowest,
    required super.highest,
  });

  factory OrderBookModel.fromJson(Map<String, dynamic> json) {
    final bids = _levels(json['bids'] as List);
    final asks = _levels(json['asks'] as List);
    final middle = (bids.first.$1 + asks.first.$1) / 2;
    final reach = [
      middle - bids.last.$1,
      asks.last.$1 - middle,
      max(middle * _widest, _priceStep(bids) * OrderBook.levels),
    ].reduce(min);
    return OrderBookModel(
      bids: _grouped(bids, middle, reach),
      asks: _grouped(asks, middle, reach),
      lowest: middle - reach,
      highest: middle + reach,
    );
  }

  static const _widest = 0.006;

  static List<_Level> _levels(List<dynamic> json) {
    return [
      for (final level in json.cast<List<dynamic>>())
        (double.parse(level.first as String), double.parse(level[1] as String)),
    ];
  }

  static double _priceStep(List<_Level> levels) {
    var step = double.infinity;
    for (var i = 1; i < levels.length; i++) {
      step = min(step, (levels[i - 1].$1 - levels[i].$1).abs());
    }
    return step.isFinite ? step : 0;
  }

  static List<double> _grouped(
    List<_Level> levels,
    double middle,
    double reach,
  ) {
    final groups = List.filled(OrderBook.levels, 0.0);
    for (final (price, size) in levels) {
      final group = ((price - middle).abs() / reach * OrderBook.levels).floor();
      if (group < OrderBook.levels) groups[group] += size;
    }
    return groups;
  }
}
