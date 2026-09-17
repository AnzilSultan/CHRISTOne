import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:flutter/material.dart';

/// Income, expense and net for the selected period as three equal tiles.
class PeriodSummaryTiles extends StatelessWidget {
  final PeriodSummary summary;
  final DashboardPeriod period;

  const PeriodSummaryTiles({
    super.key,
    required this.summary,
    required this.period,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final netColor = summary.net >= 0 ? colors.savings : colors.expense;
    // IntrinsicHeight gives the Row a real height to stretch its children to.
    // Without it, a stretch-aligned Row placed in a scrollable (unbounded
    // height) throws "BoxConstraints forces an infinite height" during
    // layout, which aborts the whole sliver list's paint and leaves the
    // Dashboard blank.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _SummaryTile(
              label: 'Income',
              value: summary.income,
              icon: Icons.arrow_downward_rounded,
              color: colors.income,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _SummaryTile(
              label: 'Expenses',
              value: summary.expense,
              icon: Icons.arrow_upward_rounded,
              color: colors.expense,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _SummaryTile(
              label: 'Net (${period.label.toLowerCase()})',
              value: summary.net,
              icon: summary.net >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              color: netColor,
              signed: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final Color color;
  final bool signed;

  const _SummaryTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.signed = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = signed && value < 0 ? '-${value.abs().asCurrency}' : value.asCurrency;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.isDarkMode ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.colorScheme.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.labelSmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
