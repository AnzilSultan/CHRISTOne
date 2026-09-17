import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:flutter/material.dart';

/// Linear gauge of [spent] against [budget]. The fill turns to the warning
/// colour at 80% and to the expense colour once the budget is exceeded.
class BudgetUsageBar extends StatelessWidget {
  final double spent;
  final double budget;
  final double height;
  final bool showLabels;

  /// Fraction of the budget at which the gauge switches to the warning colour.
  static const double warningThreshold = 0.8;

  const BudgetUsageBar({
    super.key,
    required this.spent,
    required this.budget,
    this.height = 10,
    this.showLabels = true,
  });

  bool get hasBudget => budget.isFinite && budget > 0;

  double get usage => hasBudget ? (spent.isFinite && spent > 0 ? spent / budget : 0) : 0;

  Color _fillColor(BuildContext context) {
    final colors = context.appColors;
    if (usage >= 1) return colors.expense;
    if (usage >= warningThreshold) return colors.warning;
    return colors.success;
  }

  @override
  Widget build(BuildContext context) {
    if (!hasBudget) {
      return Text(
        'No budget set',
        style: context.textTheme.bodySmall?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
      );
    }

    final fill = _fillColor(context);
    final percent = '${(usage * 100).toStringAsFixed(0)}%';

    return Semantics(
      label: '$percent of budget used, ${spent.asCurrency} of ${budget.asCurrency}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showLabels) ...[
            Row(
              children: [
                Text(
                  '$percent used',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: fill,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '${spent.asCurrency} of ${budget.asCurrency}',
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: usage.clamp(0.0, 1.0),
              minHeight: height,
              backgroundColor: context.colorScheme.surfaceContainerHighest,
              color: fill,
            ),
          ),
        ],
      ),
    );
  }
}
