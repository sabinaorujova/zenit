import 'package:flutter_test/flutter_test.dart';
import 'package:zenit/features/market/domain/entities/market_mood.dart';
import 'package:zenit/features/market/domain/entities/order_book.dart';
import 'package:zenit/shared/entities/coin.dart';

Coin coin(double change) =>
    Coin(id: '$change', name: '', symbol: '', price: 1, dayChange: change);

void main() {
  test('the mood follows the average change and stays within the scale', () {
    expect(MarketMood.from(const []).level, MoodLevel.neutral);
    expect(MarketMood.from([coin(3), coin(1)]).level, MoodLevel.greed);
    expect(MarketMood.from([coin(-3), coin(-1)]).level, MoodLevel.fear);
    expect(MarketMood.from([coin(1.04)]).level, MoodLevel.neutral);
    expect(MarketMood.from([coin(90)]).score, 100);
  });

  test('the buyer share compares both sides of the book', () {
    expect(
      const OrderBook(bids: [3], asks: [1], lowest: 0, highest: 0).buyerShare,
      0.75,
    );
    expect(
      const OrderBook(bids: [], asks: [], lowest: 0, highest: 0).buyerShare,
      0.5,
    );
  });
}
