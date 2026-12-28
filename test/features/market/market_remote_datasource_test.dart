import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zenit/core/network/api_endpoints.dart';
import 'package:zenit/features/market/data/datasources/market_remote_datasource_impl.dart';
import 'package:zenit/features/market/data/models/listing.dart';
import 'package:zenit/shared/entities/price_range.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio dio;

  Response<T> answer<T>(T data) =>
      Response(data: data, requestOptions: RequestOptions());

  List<dynamic> candles(int count, String close) =>
      List.filled(count, [0, '0', '0', '0', close]);

  void stubTicker(Future<Response<List<dynamic>>> Function() reply) {
    when(
      () => dio.get<List<dynamic>>(
        ApiEndpoints.ticker,
        queryParameters: any(named: 'queryParameters'),
      ),
    ).thenAnswer((_) => reply());
  }

  final tickers = [
    for (final listing in Listing.all)
      {'symbol': listing.pair, 'openPrice': '100.0', 'lastPrice': '110.0'},
  ];

  setUp(() => dio = MockDio());

  test('coins keep the listed order and derive the day change', () async {
    stubTicker(
      () async =>
          answer(jsonDecode(jsonEncode(tickers.reversed.toList())) as List),
    );

    final coins = await MarketRemoteDatasourceImpl(dio).coins();
    expect(coins.map((coin) => coin.id), ['btc', 'eth', 'sol', 'gram', 'xrp']);
    expect(coins.first.dayChange, closeTo(10, 1e-9));
  });

  test('a renamed coin continues the history of its former pair', () async {
    when(
      () => dio.get<List<dynamic>>(
        ApiEndpoints.candles,
        queryParameters: any(named: 'queryParameters'),
      ),
    ).thenAnswer((call) async {
      final query =
          call.namedArguments[#queryParameters] as Map<String, dynamic>;
      return query['symbol'] == 'TONUSDT'
          ? answer(candles(query['limit'] as int, '2'))
          : answer(candles(180, '1'));
    });

    final points = await MarketRemoteDatasourceImpl(dio)
        .history('gram', PriceRange.year);
    expect(points.length, 365);
    expect(points.where((point) => point == 2).length, 185);
    expect(points.last, 1);
  });

  test(
    'the order book groups sizes by their distance from the middle',
    () async {
      when(
        () => dio.get<Map<String, dynamic>>(
          ApiEndpoints.depth,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => answer({
          'bids': [
            ['99.9', '3'],
            ['99.5', '1'],
          ],
          'asks': [
            ['100.1', '1'],
            ['101', '9'],
          ],
        }),
      );

      final book = await MarketRemoteDatasourceImpl(dio).orderBook('btc');
      expect(book.lowest, closeTo(99.5, 1e-9));
      expect(book.highest, closeTo(100.5, 1e-9));
      expect(book.bidDepth.first, 0);
      expect(book.askDepth.last, 1);
      expect(book.buyerShare, greaterThan(0.7));
    },
  );

  test('a coin with a coarse price step still fills every group', () async {
    List<List<String>> side(int sign) => [
      for (var i = 1; i <= 40; i++)
        [(1 + sign * (i - 0.5) / 100).toStringAsFixed(3), '1'],
    ];
    when(
      () => dio.get<Map<String, dynamic>>(
        ApiEndpoints.depth,
        queryParameters: any(named: 'queryParameters'),
      ),
    ).thenAnswer((_) async => answer({'bids': side(-1), 'asks': side(1)}));

    final book = await MarketRemoteDatasourceImpl(dio).orderBook('gram');
    expect(book.bids, everyElement(greaterThan(0)));
    expect(book.asks, everyElement(greaterThan(0)));
  });

  test('the connection goes down and comes back with the requests', () async {
    var isDown = true;
    stubTicker(
      () async => isDown
          ? throw DioException(requestOptions: RequestOptions())
          : answer(tickers),
    );
    final datasource = MarketRemoteDatasourceImpl(
      dio,
      tick: const Duration(milliseconds: 5),
    );
    final prices = datasource.prices.listen((_) {});

    expect(await datasource.connection.first, isFalse);
    isDown = false;
    expect(
      await datasource.connection.firstWhere((isOnline) => isOnline),
      isTrue,
    );
    await prices.cancel();
  });
}
