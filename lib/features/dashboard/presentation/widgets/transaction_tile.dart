import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:flutter/material.dart';

/// One transaction row: category icon in its palette colour, title,
/// category and time, and the signed amount in the income/expense colour.
class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;
  final bool showDate;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.showDate = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.appColors.chartPalette;
    final categoryColor = palette[transaction.category.paletteIndex % palette.length];
    final amountColor = transaction.isIncome ? context.appColors.income : context.appColors.expense;
    final sign = transaction.isIncome ? '+' : '-';
    final when = showDate
        ? '${transaction.date.relativeDate}, ${transaction.date.formattedTime}'
        : transaction.date.formattedTime;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xxs),
      leading: CircleAvatar(
        backgroundColor: categoryColor.withValues(alpha: context.isDarkMode ? 0.22 : 0.14),
        foregroundColor: categoryColor,
        child: Icon(transaction.category.icon, size: 20),
      ),
      title: Text(
        transaction.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${transaction.category.displayName} • $when',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textTheme.bodySmall?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 120),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text(
            '$sign${transaction.amount.asCurrency}',
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: amountColor,
            ),
          ),
        ),
      ),
    );
  }
}
