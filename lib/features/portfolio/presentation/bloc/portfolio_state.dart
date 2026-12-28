part of 'portfolio_cubit.dart';

enum PortfolioView { assets, market }

class Position extends Equatable {
  const Position({
    required this.coin,
    required this.quantity,
    this.cost = 0,
    this.stake,
  });

  final Coin coin;
  final double quantity;
  final double cost;
  final Stake? stake;

  double get value => coin.price * quantity;

  double get available => quantity - (stake?.quantity ?? 0);

  @override
  List<Object?> get props => [coin, quantity, cost, stake];
}

class PortfolioState extends Equatable {
  const PortfolioState({
    this.isLoading = true,
    this.positions = const [],
    this.coins = const [],
    this.trends = const {},
    this.records = const [],
    this.cash = 0,
    this.view = PortfolioView.assets,
    this.isPrivate = false,
    this.selectedId,
    this.errorKey,
  });

  final bool isLoading;
  final List<Position> positions;
  final List<Coin> coins;
  final Map<String, List<double>> trends;
  final List<TradeRecord> records;
  final double cash;
  final PortfolioView view;
  final bool isPrivate;
  final String? selectedId;
  final String? errorKey;

  double get invested =>
      positions.fold(0, (sum, position) => sum + position.value);

  double get total => invested + cash;

  double get dayChange {
    if (invested == 0) return 0;
    final opening = positions.fold(
      0.0,
      (sum, p) => sum + p.quantity * p.coin.openPrice,
    );
    return (invested / opening - 1) * 100;
  }

  double get shownCost =>
      selected?.cost ??
      positions.fold(0, (sum, position) => sum + position.cost);

  double get profit => (selected?.value ?? invested) - shownCost;

  double get profitPercent => shownCost == 0 ? 0 : profit / shownCost * 100;

  List<Position> get visible => switch (view) {
    PortfolioView.assets => positions,
    PortfolioView.market => [for (final coin in coins) positionOf(coin)],
  };

  Position? get selected =>
      positions.where((p) => p.coin.id == selectedId).firstOrNull;

  double shareOf(Position position) =>
      invested == 0 ? 0 : position.value / invested;

  Position positionOf(Coin coin) {
    return positions.where((p) => p.coin.id == coin.id).firstOrNull ??
        Position(coin: coin, quantity: 0);
  }

  PortfolioState copyWith({
    bool? isLoading,
    List<Position>? positions,
    List<Coin>? coins,
    Map<String, List<double>>? trends,
    List<TradeRecord>? records,
    double? cash,
    PortfolioView? view,
    bool? isPrivate,
    String? Function()? selectedId,
    String? Function()? errorKey,
  }) {
    return PortfolioState(
      isLoading: isLoading ?? this.isLoading,
      positions: positions ?? this.positions,
      coins: coins ?? this.coins,
      trends: trends ?? this.trends,
      records: records ?? this.records,
      cash: cash ?? this.cash,
      view: view ?? this.view,
      isPrivate: isPrivate ?? this.isPrivate,
      selectedId: selectedId != null ? selectedId() : this.selectedId,
      errorKey: errorKey != null ? errorKey() : this.errorKey,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    positions,
    coins,
    trends,
    records,
    cash,
    view,
    isPrivate,
    selectedId,
    errorKey,
  ];
}
