import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/dashboard/presentation/widgets/async_section.dart';
import 'package:christone/shared/widgets/charts/budget_usage_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Month-to-date spend against the profile's monthly budget. Without a
/// budget it invites the student to set one in Settings.
class MonthlyBudgetCard extends ConsumerWidget {
  const MonthlyBudgetCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncSection<MonthSummary>(
      value: ref.watch(monthSummaryProvider),
      data: (summary) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: summary.hasBudget ? _BudgetBody(summary: summary) : const _NoBudgetBody(),
        ),
      ),
    );
  }
}

class _BudgetBody extends StatelessWidget {
  final MonthSummary summary;

  const _BudgetBody({required this.summary});

  @override
  Widget build(BuildContext context) {
    final budget = summary.monthlyBudget!;
    final remaining = summary.remainingBudget!;
    final colors = context.appColors;
    final remainingColor = remaining < 0 ? colors.expense : colors.success;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.account_balance_wallet_outlined, color: context.colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Monthly budget',
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              summary.range.start.monthYear,
              style: context.textTheme.labelMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(child: _Figure(label: 'Budget', value: budget.asCurrency)),
            Expanded(child: _Figure(label: 'Spent', value: summary.expense.asCurrency)),
            Expanded(
              child: _Figure(
                label: remaining < 0 ? 'Over by' : 'Remaining',
                value: remaining.abs().asCurrency,
                color: remainingColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        BudgetUsageBar(spent: summary.expense, budget: budget),
        if (summary.isOverBudget) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'You have gone past this month\'s budget. Review your recent expenses to get back on track.',
            style: context.textTheme.bodySmall?.copyWith(color: colors.expense),
          ),
        ],
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _Figure({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: color ?? context.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _NoBudgetBody extends StatelessWidget {
  const _NoBudgetBody();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.account_balance_wallet_outlined, color: context.colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Set a monthly budget',
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Tell us how much you plan to spend each month and we will track how much is left, '
          'warn you before you overspend and tailor your insights.',
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.tonalIcon(
            onPressed: () => context.pushNamed(RouteNames.settings),
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: const Text('Set budget'),
          ),
        ),
      ],
    );
  }
}
