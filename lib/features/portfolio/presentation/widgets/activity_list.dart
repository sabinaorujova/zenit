import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:zenit/core/constants/locale_keys.dart';
import 'package:zenit/core/theme/app_colors.dart';
import 'package:zenit/core/theme/app_spacing.dart';
import 'package:zenit/core/theme/app_typography.dart';
import 'package:zenit/core/utils/money.dart';
import 'package:zenit/features/portfolio/domain/entities/trade_record.dart';
import 'package:zenit/shared/global_widgets/cipher_text.dart';
import 'package:zenit/shared/global_widgets/section_card.dart';

class ActivityList extends StatelessWidget {
  const ActivityList({
    required this.records,
    required this.isPrivate,
    super.key,
  });

  static const _limit = 4;

  final List<TradeRecord> records;
  final bool isPrivate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(LocaleKeys.portfolioActivity.tr()),
        SectionCard(
          children: [
            for (final (index, record) in records.take(_limit).indexed) ...[
              if (index > 0) const SectionDivider(),
              _row(record),
            ],
          ],
        ),
      ],
    );
  }

  String _received(TradeRecord record) {
    if (record.symbol == TradeRecord.cash) return Money.signed(record.quantity);
    return '+${Money.quantity(record.quantity)} ${record.symbol}';
  }

  Widget _row(TradeRecord record) {
    final from = record.fromSymbol ?? TradeRecord.cash;
    return Padding(
      key: ValueKey(record.orderId),
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$from → ${record.symbol}',
                  style: AppTypography.rowNote.copyWith(color: AppColors.ink),
                ),
                Text(
                  LocaleKeys.tradeOrder.tr(args: [record.orderId]),
                  style: AppTypography.label,
                ),
              ],
            ),
          ),
          CipherText(
            isPrivate ? '••••' : _received(record),
            style: AppTypography.rowNote.copyWith(color: AppColors.ink),
            seal: isPrivate,
          ),
        ],
      ),
    );
  }
}
