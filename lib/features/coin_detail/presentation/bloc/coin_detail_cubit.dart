import 'dart:async';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/features/market/domain/usecases/get_history.dart';
import 'package:zenit/features/market/domain/entities/order_book.dart';
import 'package:zenit/features/market/domain/usecases/get_order_book.dart';
import 'package:zenit/features/market/domain/usecases/watch_prices.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/entities/price_range.dart';

class CoinDetailState extends Equatable {
  const CoinDetailState({
    required this.coin,
    this.range = PriceRange.day,
    this.points = const [],
    this.scrubIndex,
    this.draftTarget,
    this.book,
    this.errorKey,
  });

  final Coin coin;
  final PriceRange range;
  final List<double> points;
  final int? scrubIndex;
  final double? draftTarget;
  final OrderBook? book;
  final String? errorKey;

  double get price => scrubIndex == null ? coin.price : points[scrubIndex!];

  double get low => points.isEmpty ? coin.price : points.reduce(min);

  double get high => points.isEmpty ? coin.price : points.reduce(max);

  double get draftDistance =>
      ((draftTarget ?? coin.price) / coin.price - 1) * 100;

  double get change {
    if (points.isEmpty) return 0;
    final end = scrubIndex == null ? points.last : points[scrubIndex!];
    return (end / points.first - 1) * 100;
  }

  CoinDetailState copyWith({
    Coin? coin,
    PriceRange? range,
    List<double>? points,
    int? Function()? scrubIndex,
    double? Function()? draftTarget,
    OrderBook? book,
    String? Function()? errorKey,
  }) {
    return CoinDetailState(
      coin: coin ?? this.coin,
      range: range ?? this.range,
      points: points ?? this.points,
      scrubIndex: scrubIndex != null ? scrubIndex() : this.scrubIndex,
      draftTarget: draftTarget != null ? draftTarget() : this.draftTarget,
      book: book ?? this.book,
      errorKey: errorKey != null ? errorKey() : this.errorKey,
    );
  }

  @override
  List<Object?> get props => [
    coin,
    range,
    points,
    scrubIndex,
    draftTarget,
    book,
    errorKey,
  ];
}

class CoinDetailCubit extends Cubit<CoinDetailState> {
  CoinDetailCubit({
    required this._getHistory,
    required this._getOrderBook,
    required WatchPricesUseCase watchPrices,
    required Coin coin,
  }) : super(CoinDetailState(coin: coin)) {
    _prices = watchPrices().listen(_priced);
  }

  final GetHistoryUseCase _getHistory;
  final GetOrderBookUseCase _getOrderBook;
  late final StreamSubscription<List<Coin>> _prices;

  Future<void> load([PriceRange range = PriceRange.day]) async {
    if (state.book == null) unawaited(_loadBook());
    final result = await _getHistory(state.coin.id, range);
    if (isClosed) return;
    result.when(
      onSuccess: (points) => emit(
        state.copyWith(
          range: range,
          points: _withLive(points, range),
          scrubIndex: () => null,
          errorKey: () => null,
        ),
      ),
      onFailure: (failure) =>
          emit(state.copyWith(errorKey: () => failure.messageKey)),
    );
  }

  List<double> _withLive(List<double> points, PriceRange range) {
    if (points.length < 2) return points;
    final first = range == PriceRange.day ? state.coin.openPrice : points.first;
    return [first, ...points.sublist(1, points.length - 1), state.coin.price];
  }

  void scrubbed(int? index) => emit(state.copyWith(scrubIndex: () => index));

  void alertStarted(double? current) {
    emit(
      state.copyWith(
        draftTarget: () => current ?? state.coin.price,
        scrubIndex: () => null,
      ),
    );
  }

  void targetMoved(double target) =>
      emit(state.copyWith(draftTarget: () => max(0, target)));

  void alertClosed() => emit(state.copyWith(draftTarget: () => null));

  Future<void> _loadBook() async {
    final result = await _getOrderBook(state.coin.id);
    if (isClosed) return;
    result.when(
      onSuccess: (book) => emit(state.copyWith(book: book)),
      onFailure: (failure) =>
          emit(state.copyWith(errorKey: () => failure.messageKey)),
    );
  }

  void _priced(List<Coin> coins) {
    final coin = coins.where((coin) => coin.id == state.coin.id).firstOrNull;
    if (coin == null) return;
    unawaited(_loadBook());
    final points = state.points;
    emit(
      state.copyWith(
        coin: coin,
        points: points.isEmpty
            ? points
            : [...points.take(points.length - 1), coin.price],
      ),
    );
  }

  @override
  Future<void> close() async {
    await _prices.cancel();
    return super.close();
  }
}
