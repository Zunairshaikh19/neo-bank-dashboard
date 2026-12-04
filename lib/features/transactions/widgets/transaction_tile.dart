import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/transaction.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction});

  final Transaction transaction;

  Color get _color => switch (transaction.category) {
        TxCategory.food => AppColors.categoryPalette[2],
        TxCategory.shopping => AppColors.categoryPalette[5],
        TxCategory.transport => AppColors.categoryPalette[4],
        TxCategory.bills => AppColors.categoryPalette[3],
        TxCategory.entertainment => AppColors.categoryPalette[0],
        TxCategory.health => AppColors.danger,
        TxCategory.income => AppColors.accent,
        TxCategory.transfer => AppColors.primary,
      };

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(t.category.icon, color: _color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('${t.subtitle} · ${Fmt.time(t.date)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            Fmt.signedMoney(t.amount),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color:
                  t.isIncome ? AppColors.accent : theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
