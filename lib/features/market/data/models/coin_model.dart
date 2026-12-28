import 'package:zenit/features/market/data/models/listing.dart';
import 'package:zenit/shared/entities/coin.dart';

class CoinModel extends Coin {
  const CoinModel({
    required super.id,
    required super.name,
    required super.symbol,
    required super.price,
    required super.dayChange,
    super.yearlyReward,
  });

  factory CoinModel.opened(
    Listing listing, {
    required double open,
    required double price,
  }) {
    return CoinModel(
      id: listing.id,
      name: listing.name,
      symbol: listing.symbol,
      price: price,
      dayChange: open == 0 ? 0 : (price / open - 1) * 100,
      yearlyReward: listing.yearlyReward,
    );
  }

  factory CoinModel.fromJson(Listing listing, Map<String, dynamic> json) {
    return CoinModel.opened(
      listing,
      open: double.parse(json['openPrice'] as String),
      price: double.parse(json['lastPrice'] as String),
    );
  }
}
