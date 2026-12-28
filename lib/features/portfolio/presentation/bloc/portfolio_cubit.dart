import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/features/market/domain/usecases/get_coins.dart';
import 'package:zenit/features/market/domain/usecases/get_history.dart';
import 'package:zenit/features/market/domain/usecases/watch_prices.dart';
import 'package:zenit/features/portfolio/domain/entities/portfolio.dart';
import 'package:zenit/features/portfolio/domain/entities/stake.dart';
import 'package:zenit/features/portfolio/domain/entities/trade_record.dart';
import 'package:zenit/features/portfolio/domain/usecases/portfolio_usecases.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/entities/price_range.dart';

part 'portfolio_state.dart';

class PortfolioCubit extends Cubit<PortfolioState> {
  PortfolioCubit({
    required this._getPortfolio,
    required this._getCoins,
    required this._getHistory,
    required WatchPricesUseCase watchPrices,
  }) : super(const PortfolioState()) {
    _changes = _getPortfolio.changes.listen(_applied);
    _prices = watchPrices().listen(_priced);
  }

  final GetPortfolioUseCase _getPortfolio;
  final GetCoinsUseCase _getCoins;
  final GetHistoryUseCase _getHistory;
  late final StreamSubscription<Portfolio> _changes;
  late final StreamSubscription<List<Coin>> _prices;
  Portfolio? _portfolio;
  bool _isLoadingTrends = false;

  Future<void> load() async {
    final coins = await _getCoins();
    if (isClosed) return;
    coins.when(
      onSuccess: (data) =>
          emit(state.copyWith(coins: data, errorKey: () => null)),
      onFailure: (failure) =>
          emit(state.copyWith(errorKey: () => failure.messageKey)),
    );
    final portfolio = await _getPortfolio();
    if (isClosed) return;
    portfolio.when(
      onSuccess: _applied,
      onFailure: (failure) => emit(
        state.copyWith(isLoading: false, errorKey: () => failure.messageKey),
      ),
    );
    await _loadTrends();
  }

  void selected(String coinId) {
    emit(
      state.copyWith(
        selectedId: () => state.selectedId == coinId ? null : coinId,
        view: PortfolioView.assets,
      ),
    );
  }

  void viewPicked(PortfolioView view) =>
      emit(state.copyWith(view: view, selectedId: () => null));

  void privacyToggled() => emit(state.copyWith(isPrivate: !state.isPrivate));

  Future<void> _loadTrends() async {
    if (_isLoadingTrends) return;
    _isLoadingTrends = true;
    await _requestTrends();
    _isLoadingTrends = false;
  }

  Future<void> _requestTrends() async {
    for (final coin in state.coins.where(
      (coin) => !state.trends.containsKey(coin.id),
    )) {
      final result = await _getHistory(coin.id, PriceRange.day);
      if (isClosed) return;
      result.when(
        onSuccess: (points) =>
            emit(state.copyWith(trends: {...state.trends, coin.id: points})),
        onFailure: (failure) =>
            emit(state.copyWith(errorKey: () => failure.messageKey)),
      );
    }
  }

  void _priced(List<Coin> coins) {
    final trends = {
      for (final coin in coins)
        if (state.trends[coin.id] case final points?)
          coin.id: [...points.take(points.length - 1), coin.price],
    };
    emit(state.copyWith(coins: coins, trends: trends));
    if (_portfolio case final portfolio?) _applied(portfolio);
    if (trends.length < coins.length) unawaited(_loadTrends());
  }

  void _applied(Portfolio portfolio) {
    _portfolio = portfolio;
    final positions = [
      for (final coin in state.coins)
        if (portfolio.quantityOf(coin.id) > 0.000001)
          Position(
            coin: coin,
            quantity: portfolio.quantityOf(coin.id),
            cost: portfolio.costOf(coin.id),
            stake: portfolio.stakes[coin.id],
          ),
    ]..sort((a, b) => b.value.compareTo(a.value));
    emit(
      state.copyWith(
        isLoading: state.coins.isEmpty,
        positions: positions,
        cash: portfolio.cash,
        records: portfolio.records,
      ),
    );
  }

  @override
  Future<void> close() async {
    await Future.wait([_changes.cancel(), _prices.cancel()]);
    return super.close();
  }
}
