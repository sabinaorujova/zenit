import 'package:get_it/get_it.dart';
import 'package:zenit/features/simulator/presentation/bloc/simulator_cubit.dart';

void initSimulator(GetIt sl) {
  sl.registerFactory(() => SimulatorCubit(getCoins: sl(), getHistory: sl()));
}
