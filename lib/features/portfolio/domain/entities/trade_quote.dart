import 'package:equatable/equatable.dart';

class TradeQuote extends Equatable {
  const TradeQuote({required this.fee, required this.receive});

  factory TradeQuote.buy({required double amount, required double price}) {
    final fee = amount * feeRate;
    return TradeQuote(
      fee: fee,
      receive: price <= 0 ? 0 : (amount - fee) / price,
    );
  }

  factory TradeQuote.sell({required double amount}) {
    return TradeQuote(fee: amount * feeRate, receive: amount * (1 - feeRate));
  }

  factory TradeQuote.swap({
    required double quantity,
    required double fromPrice,
    required double toPrice,
  }) {
    final value = quantity * fromPrice;
    final fee = value * feeRate;
    return TradeQuote(
      fee: fee,
      receive: toPrice <= 0 ? 0 : (value - fee) / toPrice,
    );
  }

  static const feeRate = 0.005;

  final double fee;
  final double receive;

  @override
  List<Object?> get props => [fee, receive];
}
