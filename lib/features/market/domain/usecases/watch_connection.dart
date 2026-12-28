import 'package:zenit/features/market/domain/repositories/market_repository.dart';

class WatchConnectionUseCase {
  const WatchConnectionUseCase(this._repository);

  final MarketRepository _repository;

  Stream<bool> call() => _repository.connection;
}
