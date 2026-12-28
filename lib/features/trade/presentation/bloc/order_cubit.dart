import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/features/portfolio/domain/entities/trade_quote.dart';
import 'package:zenit/features/portfolio/domain/usecases/portfolio_usecases.dart';
import 'package:zenit/shared/entities/coin.dart';

enum OrderSide { buy, sell }

class Order extends Equatable {
  const Order({
    required this.coin,
    required this.side,
    required this.cash,
    required this.holding,
  });

  final Coin coin;
  final OrderSide side;
  final double cash;
  final double holding;

  double get limit => side == OrderSide.buy ? cash : holding * coin.price;

  @override
  List<Object?> get props => [coin, side, cash, holding];
}

class OrderState extends Equatable {
  const OrderState({
    this.input = '',
    this.share,
    this.isDone = false,
    this.errorKey,
  });

  final String input;
  final double? share;
  final bool isDone;
  final String? errorKey;

  double get amount => double.tryParse(input) ?? 0;

  OrderState copyWith({
    String? input,
    double? Function()? share,
    bool? isDone,
    String? Function()? errorKey,
  }) {
    return OrderState(
      input: input ?? this.input,
      share: share != null ? share() : this.share,
      isDone: isDone ?? this.isDone,
      errorKey: errorKey != null ? errorKey() : this.errorKey,
    );
  }

  @override
  List<Object?> get props => [input, share, isDone, errorKey];
}

class OrderCubit extends Cubit<OrderState> {
  OrderCubit({
    required this._buyCoin,
    required this._sellCoin,
    required this.order,
  }) : super(const OrderState());

  static const maxLength = 7;

  final BuyCoinUseCase _buyCoin;
  final SellCoinUseCase _sellCoin;
  final Order order;

  bool get canConfirm => state.amount > 0 && state.amount <= order.limit;

  TradeQuote get quote => switch (order.side) {
    OrderSide.buy => TradeQuote.buy(
      amount: state.amount,
      price: order.coin.price,
    ),
    OrderSide.sell => TradeQuote.sell(amount: state.amount),
  };

  void keyPressed(String key) {
    final input = state.input;
    if (input.length >= maxLength) return;
    if (key == '.' && input.contains('.')) return;
    if (input.contains('.') && input.split('.').last.length >= 2) return;
    if (input == '0' && key != '.') return _type(key);
    _type(input.isEmpty && key == '.' ? '0.' : '$input$key');
  }

  void erased() {
    if (state.input.isNotEmpty) {
      _type(state.input.substring(0, state.input.length - 1));
    }
  }

  void amountPicked(double amount) => _type(amount.toStringAsFixed(0));

  void sharePicked(double share) {
    final amount = (order.limit * share * 100).floor() / 100;
    _type(amount.toStringAsFixed(2), share: share);
  }

  Future<void> confirmed() async {
    if (state.isDone) return;
    final coin = order.coin;
    final result = await switch (order.side) {
      OrderSide.buy => _buyCoin(coin: coin, amount: state.amount),
      OrderSide.sell => _sellCoin(coin: coin, quantity: _quantity),
    };
    if (isClosed) return;
    result.when(
      onSuccess: (_) => emit(state.copyWith(isDone: true)),
      onFailure: (failure) =>
          emit(state.copyWith(errorKey: () => failure.messageKey)),
    );
  }

  double get _quantity {
    final share = state.share;
    return share == null
        ? state.amount / order.coin.price
        : order.holding * share;
  }

  void _type(String input, {double? share}) {
    emit(
      state.copyWith(input: input, share: () => share, errorKey: () => null),
    );
  }
}
