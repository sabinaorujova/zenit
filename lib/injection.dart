import 'package:get_it/get_it.dart';
import 'package:zenit/features/alerts/alerts_injection.dart';
import 'package:zenit/features/coin_detail/coin_detail_injection.dart';
import 'package:zenit/features/market/market_injection.dart';
import 'package:zenit/features/portfolio/portfolio_injection.dart';
import 'package:zenit/features/simulator/simulator_injection.dart';
import 'package:zenit/features/staking/staking_injection.dart';
import 'package:zenit/features/trade/trade_injection.dart';

final sl = GetIt.instance;

void setupDependencies({bool mockMode = false}) {
  initMarket(sl, mockMode: mockMode);
  initPortfolio(sl);
  initCoinDetail(sl);
  initTrade(sl);
  initSimulator(sl);
  initAlerts(sl);
  initStaking(sl);
}
