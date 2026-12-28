import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/features/shell/presentation/widgets/bottom_haze.dart';
import 'package:zenit/features/shell/presentation/widgets/shell_tab_bar.dart';
import 'package:zenit/shared/global_widgets/expand_route.dart';
import 'package:zenit/shared/global_widgets/lit_page.dart';
import 'package:zenit/features/coin_detail/presentation/bloc/coin_detail_cubit.dart';
import 'package:zenit/features/coin_detail/presentation/pages/coin_detail_page.dart';
import 'package:zenit/features/portfolio/presentation/bloc/portfolio_cubit.dart';
import 'package:zenit/features/portfolio/presentation/pages/portfolio_page.dart';
import 'package:zenit/features/simulator/presentation/bloc/simulator_cubit.dart';
import 'package:zenit/features/simulator/presentation/pages/simulator_page.dart';
import 'package:zenit/features/staking/presentation/bloc/staking_cubit.dart';
import 'package:zenit/features/staking/presentation/pages/staking_page.dart';
import 'package:zenit/features/trade/presentation/bloc/order_cubit.dart';
import 'package:zenit/features/trade/presentation/bloc/swap_cubit.dart';
import 'package:zenit/features/trade/presentation/pages/order_page.dart';
import 'package:zenit/features/trade/presentation/pages/swap_page.dart';
import 'package:zenit/injection.dart';
import 'package:zenit/shared/entities/coin.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  final _portfolio = sl<PortfolioCubit>()..load();
  int _tab = 0;

  @override
  void dispose() {
    _portfolio.close();
    super.dispose();
  }

  void _openCoin(Position position, Rect origin) {
    Navigator.of(context).push(
      ExpandRoute<void>(
        origin: origin,
        builder: (context) => BlocProvider(
          create: (_) => sl<CoinDetailCubit>(param1: position.coin)..load(),
          child: BlocBuilder<PortfolioCubit, PortfolioState>(
            bloc: _portfolio,
            builder: (context, state) {
              final current = state.positionOf(position.coin);
              return CoinDetailPage(
                position: current,
                onBuy: (coin) =>
                    _openOrder(context, coin, current.available, OrderSide.buy),
                onSell: (coin) => _openOrder(
                  context,
                  coin,
                  current.available,
                  OrderSide.sell,
                ),
                onEarn: (coin) => _openStaking(context, coin),
              );
            },
          ),
        ),
      ),
    );
  }

  void _openStaking(BuildContext context, Coin coin) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => sl<StakingCubit>(param1: coin)..load(),
          child: const StakingPage(),
        ),
      ),
    );
  }

  void _openOrder(
    BuildContext context,
    Coin coin,
    double holding,
    OrderSide side,
  ) {
    final order = Order(
      coin: coin,
      side: side,
      cash: _portfolio.state.cash,
      holding: holding,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => sl<OrderCubit>(param1: order),
          child: const OrderPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Stack(
      children: [
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: AppDurations.fast,
            child: switch (_tab) {
              0 => BlocProvider.value(
                value: _portfolio,
                child: PortfolioPage(onOpenCoin: _openCoin),
              ),
              1 => BlocProvider(
                create: (_) => sl<SwapCubit>()..load(),
                child: const SwapPage(),
              ),
              _ => BlocProvider(
                create: (_) => sl<SimulatorCubit>()..load(),
                child: const SimulatorPage(),
              ),
            },
          ),
        ),
        if (_tab == 0)
          const Positioned(left: 0, right: 0, bottom: 0, child: BottomHaze()),
        Positioned(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          bottom: AppSpacing.gutter,
          child: ShellTabBar(
            key: ValueKey(context.locale),
            selected: _tab,
            onSelected: (index) => setState(() => _tab = index),
          ),
        ),
      ],
    );
    return LitPage(child: content);
  }
}
