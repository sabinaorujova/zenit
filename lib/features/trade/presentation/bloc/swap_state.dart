part of 'swap_cubit.dart';

enum SwapStage { editing, settling, done }

class SwapState extends Equatable {
  const SwapState({
    this.coins = const [],
    this.quantities = const {},
    this.from,
    this.to,
    this.share = 0,
    this.quoteId = 0,
    this.settledSteps = 0,
    this.stage = SwapStage.editing,
    this.orderId = '',
    this.isFlipped = false,
    this.errorKey,
  });

  final List<Coin> coins;
  final Map<String, double> quantities;
  final Coin? from;
  final Coin? to;
  final double share;
  final int quoteId;
  final int settledSteps;
  final SwapStage stage;
  final String orderId;
  final bool isFlipped;
  final String? errorKey;

  double get balance => quantities[from?.id] ?? 0;

  double get quantity => balance * share;

  double get rate => to == null ? 0 : (from?.price ?? 0) / to!.price;

  bool get canConfirm => quote.receive > 0;

  TradeQuote get quote => TradeQuote.swap(
    quantity: quantity,
    fromPrice: from?.price ?? 0,
    toPrice: to?.price ?? 0,
  );

  SwapState copyWith({
    List<Coin>? coins,
    Map<String, double>? quantities,
    Coin? Function()? from,
    Coin? Function()? to,
    double? share,
    int? quoteId,
    int? settledSteps,
    SwapStage? stage,
    String? orderId,
    bool? isFlipped,
    String? Function()? errorKey,
  }) {
    return SwapState(
      coins: coins ?? this.coins,
      quantities: quantities ?? this.quantities,
      from: from != null ? from() : this.from,
      to: to != null ? to() : this.to,
      share: share ?? this.share,
      quoteId: quoteId ?? this.quoteId,
      settledSteps: settledSteps ?? this.settledSteps,
      stage: stage ?? this.stage,
      orderId: orderId ?? this.orderId,
      isFlipped: isFlipped ?? this.isFlipped,
      errorKey: errorKey != null ? errorKey() : this.errorKey,
    );
  }

  @override
  List<Object?> get props => [
    coins,
    quantities,
    from,
    to,
    share,
    quoteId,
    settledSteps,
    stage,
    orderId,
    isFlipped,
    errorKey,
  ];
}
