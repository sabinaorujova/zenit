import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:zenit/core/network/api_endpoints.dart';
import 'package:zenit/features/market/data/datasources/market_remote_datasource.dart';
import 'package:zenit/features/market/data/models/coin_model.dart';
import 'package:zenit/features/market/data/models/listing.dart';
import 'package:zenit/features/market/data/models/order_book_model.dart';
import 'package:zenit/features/market/domain/entities/order_book.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/entities/price_range.dart';

class MarketRemoteDatasourceImpl implements MarketRemoteDatasource {
  MarketRemoteDatasourceImpl(
    this._dio, {
    this.tick = const Duration(seconds: 2),
  });

  static const _bookLimit = 500;

  final Dio _dio;
  final Duration tick;
  final _connection = StreamController<bool>.broadcast();
  Timer? _timer;
  bool _isRefreshing = false;
  late final _prices = StreamController<List<Coin>>.broadcast(
    onListen: () => _timer = Timer.periodic(tick, (_) => _refresh()),
    onCancel: () => _timer?.cancel(),
  );

  @override
  Stream<List<Coin>> get prices => _prices.stream;

  @override
  Stream<bool> get connection => _connection.stream;

  @override
  Future<List<Coin>> coins() async {
    final symbols = jsonEncode([
      for (final listing in Listing.all) listing.pair,
    ]);
    final response = await _dio.get<List<dynamic>>(
      ApiEndpoints.ticker,
      queryParameters: {'symbols': symbols, 'type': 'MINI'},
    );
    final tickers = {
      for (final json in response.data!.cast<Map<String, dynamic>>())
        json['symbol']: json,
    };
    return [
      for (final listing in Listing.all)
        CoinModel.fromJson(listing, tickers[listing.pair]!),
    ];
  }

  @override
  Future<OrderBook> orderBook(String coinId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.depth,
      queryParameters: {'symbol': Listing.of(coinId).pair, 'limit': _bookLimit},
    );
    return OrderBookModel.fromJson(response.data!);
  }

  @override
  Future<List<double>> history(String coinId, PriceRange range) async {
    final listing = Listing.of(coinId);
    final (interval, count) = switch (range) {
      PriceRange.day => ('15m', 96),
      PriceRange.week => ('2h', 84),
      PriceRange.month => ('8h', 90),
      PriceRange.year => ('1d', 365),
    };
    final points = await _closes(listing.pair, interval, count);
    final missing = count - points.length;
    if (missing <= 0 || listing.formerPair == null) return points;
    return [
      ...await _closes(listing.formerPair!, interval, missing),
      ...points,
    ];
  }

  Future<List<double>> _closes(String pair, String interval, int count) async {
    final response = await _dio.get<List<dynamic>>(
      ApiEndpoints.candles,
      queryParameters: {'symbol': pair, 'interval': interval, 'limit': count},
    );
    return [
      for (final candle in response.data!.cast<List<dynamic>>())
        double.parse(candle[4] as String),
    ];
  }

  Future<void> _refresh() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    try {
      _prices.add(await coins());
      _connection.add(true);
    } on DioException {
      _connection.add(false);
    } finally {
      _isRefreshing = false;
    }
  }
}
