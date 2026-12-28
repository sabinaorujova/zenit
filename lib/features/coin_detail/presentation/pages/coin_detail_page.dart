import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/utils/chart_time.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/features/coin_detail/presentation/bloc/coin_detail_cubit.dart';
import 'package:zenit/features/coin_detail/presentation/widgets/action_pair.dart';
import 'package:zenit/features/coin_detail/presentation/widgets/target_line.dart';
import 'package:zenit/features/coin_detail/presentation/widgets/earn_row.dart';
import 'package:zenit/features/coin_detail/presentation/widgets/order_book_bars.dart';
import 'package:zenit/features/coin_detail/presentation/widgets/order_book_skeleton.dart';
import 'package:zenit/features/market/presentation/widgets/reconnect_listener.dart';
import 'package:zenit/features/portfolio/presentation/bloc/portfolio_cubit.dart';
import 'package:zenit/features/alerts/presentation/bloc/alerts_cubit.dart';
import 'package:zenit/shared/entities/coin.dart';
import 'package:zenit/shared/global_widgets/surface_box.dart';
import 'package:zenit/shared/entities/price_range.dart';
import 'package:zenit/shared/global_widgets/chart_axis.dart';
import 'package:zenit/shared/global_widgets/choice_chips.dart';
import 'package:zenit/shared/global_widgets/coin_badge.dart';
import 'package:zenit/shared/global_widgets/lit_page.dart';
import 'package:zenit/shared/global_widgets/info_row.dart';
import 'package:zenit/shared/global_widgets/line_chart.dart';
import 'package:zenit/shared/global_widgets/loading_switch.dart';
import 'package:zenit/shared/global_widgets/page_header.dart';
import 'package:zenit/shared/global_widgets/rolling_number.dart';
import 'package:zenit/shared/global_widgets/section_card.dart';
import 'package:zenit/shared/global_widgets/skeleton.dart';

class CoinDetailPage extends StatelessWidget {
  const CoinDetailPage({
    required this.position,
    required this.onBuy,
    required this.onSell,
    required this.onEarn,
    super.key,
  });

  static const _chartHeight = 272;
  static const _editingChartHeight = 400;

  final Position position;
  final ValueChanged<Coin> onBuy;
  final ValueChanged<Coin> onSell;
  final ValueChanged<Coin> onEarn;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CoinDetailCubit>();
    final alerts = context.watch<AlertsCubit>().state;
    return BlocBuilder<CoinDetailCubit, CoinDetailState>(
      builder: (context, state) {
        final coin = state.coin;
        final isEditing = state.draftTarget != null;
        final target = alerts.alerts[coin.id]?.target;
        return LitPage(
          change: state.change,
          child: ReconnectListener(
            onReconnected: () {
              if (state.points.isEmpty) cubit.load(state.range);
            },
            child: SafeArea(
              minimum: EdgeInsets.all(AppSpacing.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: coin.name,
                    canPop: true,
                    trailing: _trailing(cubit, coin, target),
                  ),
                  SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: isEditing
                          ? const NeverScrollableScrollPhysics()
                          : null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ..._quote(state),
                          SizedBox(
                            height: isEditing
                                ? _editingChartHeight.h
                                : _chartHeight.h,
                            child: LoadingSwitch(
                              isLoading: state.points.isEmpty,
                              skeleton: const SkeletonChart(),
                              builder: (context) => _chart(
                                cubit,
                                state,
                                alerts,
                                context.locale.languageCode,
                              ),
                            ),
                          ),
                          ChartAxis(span: state.range.span),
                          SizedBox(height: AppSpacing.md),
                          ChoiceChips<PriceRange>(
                            values: PriceRange.values,
                            selected: state.range,
                            label: _rangeLabel,
                            onSelected: cubit.load,
                          ),
                          SizedBox(height: AppSpacing.md),
                          if (isEditing)
                            SectionCard(
                              children: [
                                InfoRow(
                                  label: LocaleKeys.coinAlertDistance.tr(),
                                  value: Money.percent(state.draftDistance),
                                ),
                              ],
                            )
                          else
                            ..._sections(state),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  if (isEditing)
                    _alertActions(context, state, target)
                  else
                    _tradeActions(coin),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _quote(CoinDetailState state) {
    return [
      RollingNumber(
        Money.price(state.price),
        style: AppTypography.balance,
        isInstant: state.scrubIndex != null,
      ),
      LoadingSwitch(
        isLoading: state.points.isEmpty,
        skeleton: SkeletonText(AppTypography.row, width: 72),
        builder: (_) => Text(
          Money.percent(state.change),
          style: AppTypography.row.copyWith(
            color: state.change >= 0 ? AppColors.gain : AppColors.loss,
          ),
        ),
      ),
    ];
  }

  List<Widget> _sections(CoinDetailState state) {
    final coin = state.coin;
    return [
      SectionCard(
        children: [
          InfoRow(
            label: LocaleKeys.coinHolding.tr(),
            value:
                '${Money.quantity(position.quantity)} ${coin.symbol} · ${Money.usd(position.quantity * coin.price)}',
          ),
          if (coin.yearlyReward > 0 && position.quantity > 0) ...[
            const SectionDivider(),
            EarnRow(
              coin: coin,
              stake: position.stake,
              onTap: () => onEarn(coin),
            ),
          ],
        ],
      ),
      SizedBox(height: AppSpacing.md),
      SectionCard(
        children: [
          SectionTitle(LocaleKeys.coinBook.tr()),
          LoadingSwitch(
            isLoading: state.book == null,
            skeleton: const OrderBookSkeleton(),
            builder: (_) => OrderBookBars(book: state.book!),
          ),
        ],
      ),
    ];
  }

  Widget _trailing(CoinDetailCubit cubit, Coin coin, double? target) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: LocaleKeys.coinAlert.tr(),
          child: GestureDetector(
            onTap: () => cubit.alertStarted(target),
            child: SizedBox.square(
              dimension: 44.w,
              child: SurfaceBox(
                radius: AppRadius.pill,
                child: Icon(
                  target == null
                      ? Icons.notifications_none_rounded
                      : Icons.notifications_active_rounded,
                  size: 20.w,
                  color: target == null ? AppColors.ink : AppColors.flood,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: AppSpacing.sm),
        Hero(
          tag: coin.id,
          child: CoinBadge(coinId: coin.id, size: 44),
        ),
      ],
    );
  }

  Widget _chart(
    CoinDetailCubit cubit,
    CoinDetailState state,
    AlertsState alerts,
    String locale,
  ) {
    final draft = state.draftTarget;
    final reached = alerts.reached?.coin.id == state.coin.id
        ? alerts.reached
        : null;
    final target =
        draft ?? reached?.target ?? alerts.alerts[state.coin.id]?.target;
    final margin = 12.h;
    return Stack(
      children: [
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: margin),
            child: LineChart(
              points: state.points,
              selected: state.scrubIndex,
              onScrub: draft == null ? cubit.scrubbed : null,
              tooltip: (progress) =>
                  ChartTime.point(state.range.span, progress, locale),
              levelLabel: draft == null ? Money.price : null,
            ),
          ),
        ),
        if (target != null)
          Positioned.fill(
            child: TargetLine(
              low: state.low,
              high: state.high,
              target: target,
              margin: margin,
              isReached: draft == null && reached != null,
              onMoved: draft == null ? null : cubit.targetMoved,
            ),
          ),
        if (draft != null)
          Positioned(
            right: 0,
            bottom: 0,
            child: Text(
              LocaleKeys.coinAlertHint.tr(),
              style: AppTypography.label,
            ),
          ),
      ],
    );
  }

  Widget _tradeActions(Coin coin) {
    return ActionPair(
      primary: LocaleKeys.coinBuy.tr(),
      onPrimary: () => onBuy(coin),
      secondary: LocaleKeys.coinSell.tr(),
      onSecondary: position.available > 0 ? () => onSell(coin) : null,
    );
  }

  Widget _alertActions(
    BuildContext context,
    CoinDetailState state,
    double? target,
  ) {
    final cubit = context.read<CoinDetailCubit>();
    final alerts = context.read<AlertsCubit>();
    return ActionPair(
      primary: LocaleKeys.coinAlertSet.tr(),
      onPrimary: () {
        alerts.placed(state.coin, state.draftTarget!);
        cubit.alertClosed();
      },
      secondary:
          (target == null
                  ? LocaleKeys.coinAlertCancel
                  : LocaleKeys.coinAlertRemove)
              .tr(),
      onSecondary: () {
        if (target != null) alerts.removed(state.coin.id);
        cubit.alertClosed();
      },
    );
  }

  String _rangeLabel(PriceRange range) => switch (range) {
    PriceRange.day => LocaleKeys.coinDay,
    PriceRange.week => LocaleKeys.coinWeek,
    PriceRange.month => LocaleKeys.coinMonth,
    PriceRange.year => LocaleKeys.coinYear,
  }.tr();
}
