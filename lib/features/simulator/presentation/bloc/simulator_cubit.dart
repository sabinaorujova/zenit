import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/features/market/domain/usecases/get_coins.dart';
import 'package:zenit/features/market/domain/usecases/get_history.dart';
import 'package:zenit/features/simulator/domain/entities/simulation.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/entities/price_range.dart';

class SimulatorState extends Equatable {
  const SimulatorState({
    this.coins = const [],
    this.coin,
    this.history = const [],
    this.amount = 100,
    this.months = 12,
    this.strategy = Strategy.once,
    this.scrubIndex,
    this.errorKey,
  });

  final List<Coin> coins;
  final Coin? coin;
  final List<double> history;
  final double amount;
  final int months;
  final Strategy strategy;
  final int? scrubIndex;
  final String? errorKey;

  Simulation get simulation => Simulation.from(
    history: history,
    amount: amount,
    months: months,
    strategy: strategy,
  );

  Duration get span => PriceRange.year.span * (months / 12);

  SimulatorState copyWith({
    List<Coin>? coins,
    Coin? coin,
    List<double>? history,
    double? amount,
    int? months,
    Strategy? strategy,
    int? scrubIndex,
    String? errorKey,
  }) {
    return SimulatorState(
      coins: coins ?? this.coins,
      coin: coin ?? this.coin,
      history: history ?? this.history,
      amount: amount ?? this.amount,
      months: months ?? this.months,
      strategy: strategy ?? this.strategy,
      scrubIndex: scrubIndex,
      errorKey: errorKey ?? this.errorKey,
    );
  }

  @override
  List<Object?> get props => [
    coins,
    coin,
    history,
    amount,
    months,
    strategy,
    scrubIndex,
    errorKey,
  ];
}

class SimulatorCubit extends Cubit<SimulatorState> {
  SimulatorCubit({required this._getCoins, required this._getHistory})
    : super(const SimulatorState());

  final GetCoinsUseCase _getCoins;
  final GetHistoryUseCase _getHistory;

  Future<void> load() async {
    final result = await _getCoins();
    if (isClosed) return;
    await result.when(
      onSuccess: (coins) {
        emit(state.copyWith(coins: coins));
        return coinPicked(coins.first);
      },
      onFailure: (failure) async =>
          emit(state.copyWith(errorKey: failure.messageKey)),
    );
  }

  Future<void> coinPicked(Coin coin) async {
    final result = await _getHistory(coin.id, PriceRange.year);
    if (isClosed) return;
    result.when(
      onSuccess: (history) =>
          emit(state.copyWith(coin: coin, history: history)),
      onFailure: (failure) =>
          emit(state.copyWith(errorKey: failure.messageKey)),
    );
  }

  void amountPicked(double amount) => emit(state.copyWith(amount: amount));

  void strategyPicked(Strategy strategy) =>
      emit(state.copyWith(strategy: strategy));

  void scrubbed(int? index) => emit(state.copyWith(scrubIndex: index));

  void monthsChanged(int months) => emit(state.copyWith(months: months));
}
