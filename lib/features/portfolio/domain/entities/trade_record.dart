import 'package:equatable/equatable.dart';

class TradeRecord extends Equatable {
  const TradeRecord({
    required this.symbol,
    required this.quantity,
    required this.orderId,
    this.fromSymbol,
  });

  static const cash = 'USD';

  final String symbol;
  final double quantity;
  final String orderId;
  final String? fromSymbol;

  @override
  List<Object?> get props => [symbol, quantity, orderId, fromSymbol];
}
