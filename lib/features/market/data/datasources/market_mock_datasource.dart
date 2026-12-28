import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:zenit/core/network/failure.dart';
import 'package:zenit/features/market/data/datasources/market_remote_datasource.dart';
import 'package:zenit/features/market/data/models/coin_model.dart';
import 'package:zenit/features/market/data/models/listing.dart';
import 'package:zenit/features/market/domain/entities/order_book.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/entities/price_range.dart';

typedef PriceHistory = Map<String, Map<PriceRange, List<double>>>;

class MarketMockDatasource implements MarketRemoteDatasource {
  MarketMockDatasource({Random? random, Future<String> Function()? readHistory})
    : _random = random ?? Random(),
      _readHistory =
          readHistory ??
          (() => rootBundle.loadString('assets/market/history.json'));

  static const tick = Duration(seconds: 2);
  static const _volatility = 0.0005;
  static const _bookStep = 0.0005;

  final Random _random;
  final Future<String> Function() _readHistory;
  Timer? _timer;
  PriceHistory _history = const {};
  List<Coin> _coins = const [];
  late final Future<void> _ready = _load();
  late final _prices = StreamController<List<Coin>>.broadcast(
    onListen: () => _timer = Timer.periodic(tick, (_) => _move()),
    onCancel: () => _timer?.cancel(),
  );

  @override
  Stream<List<Coin>> get prices => _prices.stream;

  @override
  Stream<bool> get connection => const Stream.empty();

  @override
  Future<List<Coin>> coins() async {
    await _ready;
    return _coins;
  }

  @override
  Future<OrderBook> orderBook(String coinId) async {
    final coin = await _coinOf(coinId);
    final lean = (coin.dayChange / 20).clamp(-0.3, 0.3);
    List<double> side(double weight) {
      return List.generate(
        OrderBook.levels,
        (i) => (0.3 + i * 0.07) * weight * (0.6 + _random.nextDouble() * 0.8),
      );
    }

    const reach = _bookStep * OrderBook.levels;
    return OrderBook(
      bids: side(1 + lean),
      asks: side(1 - lean),
      lowest: coin.price * (1 - reach),
      highest: coin.price * (1 + reach),
    );
  }

  @override
  Future<List<double>> history(String coinId, PriceRange range) async {
    final coin = await _coinOf(coinId);
    final points = _history[coinId]![range]!;
    return [...points.take(points.length - 1), coin.price];
  }

  Future<Coin> _coinOf(String coinId) async {
    await _ready;
    final coin = _coins.where((coin) => coin.id == coinId).firstOrNull;
    if (coin == null) throw const ValidationFailure('errors.unknownCoin');
    return coin;
  }

  Future<void> _load() async {
    final json = jsonDecode(await _readHistory()) as Map<String, dynamic>;
    _history = {
      for (final MapEntry(key: id, value: ranges) in json.entries)
        id: {
          for (final range in PriceRange.values)
            range: [
              for (final price
                  in (ranges as Map<String, dynamic>)[range.name] as List)
                (price as num).toDouble(),
            ],
        },
    };
    _coins = [
      for (final listing in Listing.all)
        _opened(listing, _history[listing.id]![PriceRange.day]!),
    ];
  }

  Coin _opened(Listing listing, List<double> day) =>
      CoinModel.opened(listing, open: day.first, price: day.last);

  void _move() {
    if (_coins.isEmpty) return;
    _coins = [
      for (final coin in _coins)
        coin.at(
          _nextPrice(coin.price, _history[coin.id]![PriceRange.day]!.last),
        ),
    ];
    _prices.add(_coins);
  }

  double _nextPrice(double price, double anchor) {
    final pull = (anchor - price) / anchor * 0.05;
    return price * (1 + pull + (_random.nextDouble() - 0.5) * _volatility);
  }
}
