import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/core/network/failure.dart';
import 'package:zenit/features/market/domain/usecases/get_coins.dart';
import 'package:zenit/features/portfolio/domain/entities/portfolio.dart';
import 'package:zenit/features/portfolio/domain/entities/trade_quote.dart';
import 'package:zenit/features/portfolio/domain/usecases/portfolio_usecases.dart';
import 'package:zenit/shared/entities/coin.dart';

part 'swap_state.dart';

class SwapCubit extends Cubit<SwapState> {
  SwapCubit({
    required this._getCoins,
    required this._getPortfolio,
    required this._swapCoins,
    required this.quoteLife,
    required this.stepTime,
  }) : super(const SwapState());

  static const settlementSteps = 3;
  static const retryDelay = Duration(seconds: 3);

  final GetCoinsUseCase _getCoins;
  final GetPortfolioUseCase _getPortfolio;
  final SwapCoinsUseCase _swapCoins;
  final Duration quoteLife;
  final Duration stepTime;
  Timer? _expiry;

  Future<void> load() async {
    final portfolio = await _getPortfolio();
    if (isClosed) return;
    portfolio.when(
      onSuccess: (data) => emit(
        state.copyWith(
          quantities: {
            for (final id in data.quantities.keys) id: data.availableOf(id),
          },
        ),
      ),
      onFailure: _failed,
    );
    await requote();
  }

  Future<void> requote() async {
    _expiry?.cancel();
    final result = await _getCoins();
    if (isClosed) return;
    result.when(onSuccess: _quoted, onFailure: _failed);
    if (result is ApiFailure) _expiry = Timer(retryDelay, requote);
  }

  void shareChanged(double share) =>
      emit(state.copyWith(share: share, errorKey: () => null));

  void flipped() {
    emit(
      state.copyWith(
        from: () => state.to,
        to: () => state.from,
        isFlipped: !state.isFlipped,
        share: 0,
      ),
    );
  }

  void picked(Coin coin, {required bool isFrom}) {
    final other = isFrom ? state.to : state.from;
    if (coin.id == other?.id) return flipped();
    emit(
      state.copyWith(
        from: isFrom ? () => coin : null,
        to: isFrom ? null : () => coin,
        share: 0,
      ),
    );
  }

  Future<void> confirmed() async {
    if (state.stage != SwapStage.editing || !state.canConfirm) return;
    final (from, to) = (state.from!, state.to!);
    _expiry?.cancel();
    final result = await _swapCoins(
      from: from,
      to: to,
      quantity: state.quantity,
    );
    if (isClosed) return;
    await result.when(onSuccess: _settle, onFailure: _rejected);
  }

  Future<void> restarted() async {
    emit(state.copyWith(stage: SwapStage.editing, share: 0, settledSteps: 0));
    await load();
  }

  Future<void> _rejected(Failure failure) async {
    await requote();
    if (!isClosed) _failed(failure);
  }

  Future<void> _settle(Portfolio portfolio) async {
    emit(
      state.copyWith(
        stage: SwapStage.settling,
        settledSteps: 0,
        orderId: portfolio.records.firstOrNull?.orderId,
      ),
    );
    for (var step = 1; step <= settlementSteps; step++) {
      await Future<void>.delayed(stepTime);
      if (isClosed) return;
      emit(state.copyWith(settledSteps: step));
    }
    await Future<void>.delayed(stepTime);
    if (!isClosed) emit(state.copyWith(stage: SwapStage.done));
  }

  void _quoted(List<Coin> coins) {
    if (state.stage != SwapStage.editing) return;
    Coin latest(Coin? coin, int fallback) => coins.firstWhere(
      (c) => c.id == coin?.id,
      orElse: () => coins[fallback],
    );
    emit(
      state.copyWith(
        coins: coins,
        from: () => latest(state.from, 0),
        to: () => latest(state.to, 1),
        quoteId: state.quoteId + 1,
        errorKey: () => null,
      ),
    );
    _expiry?.cancel();
    _expiry = Timer(quoteLife, requote);
  }

  void _failed(Failure failure) =>
      emit(state.copyWith(errorKey: () => failure.messageKey));

  @override
  Future<void> close() {
    _expiry?.cancel();
    return super.close();
  }
}
