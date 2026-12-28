import 'package:zenit/shared/entities/coin.dart';

enum MoodLevel { fear, neutral, greed }

class MarketMood {
  const MarketMood(this.score);

  factory MarketMood.from(List<Coin> coins) {
    if (coins.isEmpty) return const MarketMood(50);
    final average =
        coins.fold(0.0, (sum, coin) => sum + coin.dayChange) / coins.length;
    return MarketMood((50 + average * 10).clamp(0, 100).roundToDouble());
  }

  final double score;

  MoodLevel get level => switch (score) {
    < 40 => MoodLevel.fear,
    <= 60 => MoodLevel.neutral,
    _ => MoodLevel.greed,
  };
}
