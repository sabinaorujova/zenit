import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/features/portfolio/presentation/bloc/portfolio_cubit.dart';
import 'package:zenit/features/portfolio/presentation/widgets/activity_list.dart';
import 'package:zenit/features/portfolio/presentation/widgets/allocation_tiles.dart';
import 'package:zenit/features/market/domain/entities/market_mood.dart';
import 'package:zenit/features/portfolio/presentation/widgets/mood_gauge.dart';
import 'package:zenit/features/portfolio/presentation/widgets/portfolio_balance.dart';
import 'package:zenit/features/portfolio/presentation/widgets/portfolio_header.dart';
import 'package:zenit/features/portfolio/presentation/widgets/portfolio_skeleton.dart';
import 'package:zenit/features/portfolio/presentation/widgets/position_tile.dart';
import 'package:zenit/shared/global_widgets/choice_chips.dart';
import 'package:zenit/shared/global_widgets/info_row.dart';
import 'package:zenit/shared/global_widgets/loading_switch.dart';
import 'package:zenit/shared/global_widgets/reveal.dart';
import 'package:zenit/shared/global_widgets/section_card.dart';

class PortfolioPage extends StatelessWidget {
  const PortfolioPage({required this.onOpenCoin, super.key});

  final void Function(Position position, Rect origin) onOpenCoin;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PortfolioCubit, PortfolioState>(
      builder: (context, state) {
        return LoadingSwitch(
          isLoading: state.isLoading,
          skeleton: const PortfolioSkeleton(),
          builder: (context) => _content(context, state),
        );
      },
    );
  }

  Widget _content(BuildContext context, PortfolioState state) {
    final cubit = context.read<PortfolioCubit>();
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        MediaQuery.paddingOf(context).top + AppSpacing.md,
        AppSpacing.gutter,
        AppSize.tabBarReserve,
      ),
      children: [
        PortfolioHeader(
          isPrivate: state.isPrivate,
          onPrivacyToggled: cubit.privacyToggled,
        ),
        SizedBox(height: AppSpacing.xl),
        PortfolioBalance(state: state),
        SizedBox(height: AppSpacing.xl),
        SectionTitle(LocaleKeys.portfolioSplit.tr()),
        AllocationTiles(state: state, onSelected: cubit.selected),
        SizedBox(height: AppSpacing.xl),
        ChoiceChips<PortfolioView>(
          values: PortfolioView.values,
          selected: state.view,
          label: _viewLabel,
          onSelected: cubit.viewPicked,
        ),
        SizedBox(height: AppSpacing.md),
        if (state.view == PortfolioView.market) ...[
          MoodGauge(
            mood: MarketMood.from(state.coins),
            coinCount: state.coins.length,
          ),
          SizedBox(height: AppSpacing.md),
        ],
        SectionCard(
          children: [
            for (final (index, position) in state.visible.indexed)
              Reveal(
                key: ValueKey((state.view, position.coin.id)),
                order: index,
                child: PositionTile(
                  position: position,
                  state: state,
                  onTap: (origin) => onOpenCoin(position, origin),
                ),
              ),
            if (state.view == PortfolioView.assets) ...[
              const SectionDivider(),
              InfoRow(
                label: LocaleKeys.portfolioCash.tr(),
                value: state.isPrivate ? r'$••••' : Money.usd(state.cash),
              ),
            ],
          ],
        ),
        SizedBox(height: AppSpacing.xl),
        ActivityList(records: state.records, isPrivate: state.isPrivate),
      ],
    );
  }

  String _viewLabel(PortfolioView view) => switch (view) {
    PortfolioView.assets => LocaleKeys.portfolioAssets.tr(),
    PortfolioView.market => LocaleKeys.portfolioMarket.tr(),
  };
}
