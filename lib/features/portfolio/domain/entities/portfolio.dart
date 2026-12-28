import 'package:equatable/equatable.dart';
import 'package:zenit/features/portfolio/domain/entities/stake.dart';
import 'package:zenit/features/portfolio/domain/entities/trade_record.dart';

class Portfolio extends Equatable {
  const Portfolio({
    required this.cash,
    required this.quantities,
    this.costs = const {},
    this.records = const [],
    this.stakes = const {},
  });

  final double cash;
  final Map<String, double> quantities;
  final Map<String, double> costs;
  final List<TradeRecord> records;
  final Map<String, Stake> stakes;

  double quantityOf(String coinId) => quantities[coinId] ?? 0;

  double costOf(String coinId) => costs[coinId] ?? 0;

  double availableOf(String coinId) =>
      quantityOf(coinId) - (stakes[coinId]?.quantity ?? 0);

  Portfolio copyWith({
    double? cash,
    Map<String, double>? quantities,
    Map<String, double>? costs,
    List<TradeRecord>? records,
    Map<String, Stake>? stakes,
  }) {
    return Portfolio(
      cash: cash ?? this.cash,
      quantities: quantities ?? this.quantities,
      costs: costs ?? this.costs,
      records: records ?? this.records,
      stakes: stakes ?? this.stakes,
    );
  }

  @override
  List<Object?> get props => [cash, quantities, costs, records, stakes];
}
