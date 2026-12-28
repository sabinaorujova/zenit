import 'package:zenit/core/network/failure.dart';

class Listing {
  const Listing({
    required this.id,
    required this.name,
    required this.symbol,
    this.yearlyReward = 0,
    this.formerPair,
  });

  static const all = [
    Listing(id: 'btc', name: 'Bitcoin', symbol: 'BTC'),
    Listing(id: 'eth', name: 'Ethereum', symbol: 'ETH', yearlyReward: 3.1),
    Listing(id: 'sol', name: 'Solana', symbol: 'SOL', yearlyReward: 6.8),
    Listing(
      id: 'gram',
      name: 'Gram',
      symbol: 'GRAM',
      yearlyReward: 4.2,
      formerPair: 'TONUSDT',
    ),
    Listing(id: 'xrp', name: 'XRP', symbol: 'XRP'),
  ];

  static Listing of(String id) {
    return all.firstWhere(
      (listing) => listing.id == id,
      orElse: () => throw const ValidationFailure('errors.unknownCoin'),
    );
  }

  final String id;
  final String name;
  final String symbol;
  final double yearlyReward;
  final String? formerPair;

  String get pair => '${symbol}USDT';
}
