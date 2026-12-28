import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zenit/core/network/failure.dart';
import 'package:zenit/features/market/data/datasources/market_mock_datasource.dart';
import 'package:zenit/shared/entities/price_range.dart';

void main() {
  late MarketMockDatasource datasource;

  setUp(() {
    datasource = MarketMockDatasource(
      readHistory: () => File('assets/market/history.json').readAsString(),
    );
  });

  test('every range of every coin ends at its current price', () async {
    for (final coin in await datasource.coins()) {
      for (final range in PriceRange.values) {
        final points = await datasource.history(coin.id, range);
        expect(points.last, coin.price);
        expect(points.length, greaterThan(80));
      }
    }
  });

  test('the day change matches the day chart', () async {
    final coin = (await datasource.coins()).first;
    final day = await datasource.history(coin.id, PriceRange.day);
    expect(coin.openPrice, closeTo(day.first, 1e-6));
  });

  test('an unknown coin is a validation failure', () {
    expect(
      datasource.history('none', PriceRange.day),
      throwsA(isA<ValidationFailure>()),
    );
  });
}
