import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/features/alerts/domain/entities/price_alert.dart';
import 'package:zenit/features/market/domain/usecases/watch_prices.dart';
import 'package:zenit/shared/entities/coin.dart';

class AlertsState extends Equatable {
  const AlertsState({this.alerts = const {}, this.reached});

  final Map<String, PriceAlert> alerts;
  final PriceAlert? reached;

  @override
  List<Object?> get props => [alerts, reached];
}

class AlertsCubit extends Cubit<AlertsState> {
  AlertsCubit({
    required WatchPricesUseCase watchPrices,
    required this.bannerLife,
  }) : super(const AlertsState()) {
    _prices = watchPrices().listen(_priced);
  }

  final Duration bannerLife;
  late final StreamSubscription<List<Coin>> _prices;
  Timer? _banner;

  void placed(Coin coin, double target) {
    emit(
      AlertsState(
        alerts: {
          ...state.alerts,
          coin.id: PriceAlert(coin: coin, target: target),
        },
        reached: state.reached,
      ),
    );
  }

  void removed(String coinId) =>
      emit(AlertsState(alerts: _without(coinId), reached: state.reached));

  void dismissed() {
    _banner?.cancel();
    emit(AlertsState(alerts: state.alerts));
  }

  void _priced(List<Coin> coins) {
    for (final coin in coins) {
      final alert = state.alerts[coin.id];
      if (alert == null || !alert.isReachedAt(coin.price)) continue;
      emit(AlertsState(alerts: _without(coin.id), reached: alert));
      _banner?.cancel();
      _banner = Timer(bannerLife, dismissed);
    }
  }

  Map<String, PriceAlert> _without(String coinId) =>
      {...state.alerts}..remove(coinId);

  @override
  Future<void> close() async {
    _banner?.cancel();
    await _prices.cancel();
    return super.close();
  }
}
