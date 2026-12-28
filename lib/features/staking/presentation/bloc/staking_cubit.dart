import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/core/network/api_result.dart';
import 'package:zenit/features/portfolio/domain/entities/portfolio.dart';
import 'package:zenit/features/portfolio/domain/entities/stake.dart';
import 'package:zenit/features/portfolio/domain/usecases/portfolio_usecases.dart';
import 'package:zenit/shared/entities/coin.dart';

class StakingState extends Equatable {
  const StakingState({
    this.available = 0,
    this.share = 0.5,
    this.stake,
    this.errorKey,
  });

  final double available;
  final double share;
  final Stake? stake;
  final String? errorKey;

  double get quantity => stake?.quantity ?? available * share;

  @override
  List<Object?> get props => [available, share, stake, errorKey];
}

class StakingCubit extends Cubit<StakingState> {
  StakingCubit({
    required this._getPortfolio,
    required this._stakeCoin,
    required this._unstakeCoin,
    required this.coin,
  }) : super(const StakingState());

  final GetPortfolioUseCase _getPortfolio;
  final StakeCoinUseCase _stakeCoin;
  final UnstakeCoinUseCase _unstakeCoin;
  final Coin coin;

  Future<void> load() async => _show(await _getPortfolio());

  void shareChanged(double share) =>
      emit(StakingState(available: state.available, share: share));

  Future<void> confirmed() async {
    final result = state.stake == null
        ? await _stakeCoin(coin: coin, quantity: state.quantity)
        : await _unstakeCoin(coin);
    _show(result);
  }

  void _show(ApiResult<Portfolio> result) {
    if (isClosed) return;
    result.when(
      onSuccess: (portfolio) => emit(
        StakingState(
          available: portfolio.availableOf(coin.id),
          share: state.share,
          stake: portfolio.stakes[coin.id],
        ),
      ),
      onFailure: (failure) => emit(
        StakingState(
          available: state.available,
          share: state.share,
          stake: state.stake,
          errorKey: failure.messageKey,
        ),
      ),
    );
  }
}
