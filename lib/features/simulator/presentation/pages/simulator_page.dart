import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/utils/chart_time.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/features/market/presentation/widgets/reconnect_listener.dart';
import 'package:zenit/features/simulator/presentation/bloc/simulator_cubit.dart';
import 'package:zenit/features/simulator/domain/entities/simulation.dart';
import 'package:zenit/features/simulator/presentation/widgets/amount_stepper.dart';
import 'package:zenit/features/simulator/presentation/widgets/coin_picker.dart';
import 'package:zenit/features/simulator/presentation/widgets/simulation_summary.dart';
import 'package:zenit/features/simulator/presentation/widgets/simulator_skeleton.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/global_widgets/chart_axis.dart';
import 'package:zenit/shared/global_widgets/choice_chips.dart';
import 'package:zenit/shared/global_widgets/line_chart.dart';
import 'package:zenit/shared/global_widgets/loading_switch.dart';
import 'package:zenit/shared/global_widgets/page_header.dart';
import 'package:zenit/shared/global_widgets/info_row.dart';
import 'package:zenit/shared/global_widgets/section_card.dart';
import 'package:zenit/shared/global_widgets/tick_slider.dart';

class SimulatorPage extends StatefulWidget {
  const SimulatorPage({super.key});

  @override
  State<SimulatorPage> createState() => _SimulatorPageState();
}

class _SimulatorPageState extends State<SimulatorPage>
    with SingleTickerProviderStateMixin {
  static const _amounts = [100.0, 500.0, 1000.0, 5000.0];

  late final _cubit = context.read<SimulatorCubit>();
  late final _replay =
      AnimationController(vsync: this, duration: AppDurations.replay)
        ..addListener(_advance)
        ..addStatusListener(_finish);

  void _advance() {
    final last = _cubit.state.simulation.values.length - 1;
    if (last > 0) _cubit.scrubbed((_replay.value * last).round());
  }

  void _finish(AnimationStatus status) {
    if (status == AnimationStatus.completed) _cubit.scrubbed(null);
  }

  void _toggleReplay() {
    if (!_replay.isAnimating) {
      _replay.forward(from: 0);
      return;
    }
    _replay.stop();
    _cubit.scrubbed(null);
  }

  void _scrub(int? index) {
    _replay.stop();
    _cubit.scrubbed(index);
  }

  @override
  void dispose() {
    _replay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SimulatorCubit, SimulatorState>(
      builder: (context, state) {
        final coin = state.coin;
        final page = LoadingSwitch(
          isLoading: coin == null,
          skeleton: const SimulatorSkeleton(),
          builder: (context) => _content(context, state, coin!),
        );
        return ReconnectListener(
          onReconnected: () {
            if (coin == null) _cubit.load();
          },
          child: page,
        );
      },
    );
  }

  Widget _content(BuildContext context, SimulatorState state, Coin coin) {
    final simulation = state.simulation;
    final isMonthly = state.strategy == Strategy.monthly;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        MediaQuery.paddingOf(context).top + AppSpacing.md,
        AppSpacing.gutter,
        AppSize.tabBarReserve,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(title: LocaleKeys.simulatorTitle.tr()),
          SizedBox(height: AppSpacing.sm),
          ..._choices(state, coin),
          SizedBox(height: AppSpacing.lg),
          SimulationSummary(
            simulation: simulation,
            isDepositDrawn: isMonthly,
            scrubIndex: state.scrubIndex,
          ),
          SizedBox(height: AppSpacing.md),
          Expanded(
            child: LineChart(
              points: simulation.values,
              reference: isMonthly ? simulation.deposits : null,
              marks: isMonthly ? simulation.purchases : const [],
              fall: isMonthly ? null : simulation.fall,
              selected: state.scrubIndex,
              onScrub: _scrub,
              tooltip: (progress) => ChartTime.point(
                state.span,
                progress,
                context.locale.languageCode,
              ),
              levelLabel: isMonthly ? null : Money.usd,
            ),
          ),
          ChartAxis(span: state.span),
          SizedBox(height: AppSpacing.sm),
          SectionCard(
            children: [
              InfoRow(
                label: LocaleKeys.simulatorDrawdown.tr(),
                value: Money.percent(simulation.drawdown),
              ),
              const SectionDivider(),
              _period(state),
              TickSlider(
                steps: 11,
                step: state.months - 1,
                onChanged: (step) => _cubit.monthsChanged(step + 1),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Text(LocaleKeys.simulatorNote.tr(), style: AppTypography.label),
        ],
      ),
    );
  }

  List<Widget> _choices(SimulatorState state, Coin coin) {
    return [
      CoinPicker(
        coins: state.coins,
        selected: coin,
        onPicked: _cubit.coinPicked,
      ),
      SizedBox(height: AppSpacing.lg),
      Row(
        children: [
          Expanded(
            flex: 3,
            child: AmountStepper(
              amounts: _amounts,
              amount: state.amount,
              onPicked: _cubit.amountPicked,
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 4,
            child: ChoiceChips<Strategy>(
              values: Strategy.values,
              selected: state.strategy,
              label: _strategyLabel,
              onSelected: _cubit.strategyPicked,
            ),
          ),
        ],
      ),
    ];
  }

  Widget _period(SimulatorState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          LocaleKeys.simulatorMonths.tr(args: ['${state.months}']),
          style: AppTypography.row,
        ),
        IconButton(
          tooltip: LocaleKeys.simulatorReplay.tr(),
          onPressed: _toggleReplay,
          icon: Icon(
            _replay.isAnimating ? Icons.stop_rounded : Icons.play_arrow_rounded,
            size: 28.w,
            color: AppColors.flood,
          ),
        ),
      ],
    );
  }

  String _strategyLabel(Strategy strategy) => switch (strategy) {
    Strategy.once => LocaleKeys.simulatorOnce.tr(),
    Strategy.monthly => LocaleKeys.simulatorMonthly.tr(),
  };
}
