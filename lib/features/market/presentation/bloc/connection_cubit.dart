import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/features/market/domain/usecases/watch_connection.dart';

class ConnectionCubit extends Cubit<bool> {
  ConnectionCubit({required WatchConnectionUseCase watchConnection})
    : super(true) {
    _connection = watchConnection().listen(emit);
  }

  late final StreamSubscription<bool> _connection;

  @override
  Future<void> close() async {
    await _connection.cancel();
    return super.close();
  }
}
