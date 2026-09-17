import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/features/dashboard/domain/services/financial_insight_service.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/dashboard/presentation/widgets/async_section.dart';
import 'package:christone/features/dashboard/presentation/widgets/insight_card.dart';
import 'package:christone/features/dashboard/presentation/widgets/period_selector.dart';
import 'package:christone/shared/widgets/cards/gradient_card.dart';
import 'package:christone/shared/widgets/charts/budget_usage_bar.dart';
import 'package:christone/shared/widgets/charts/income_vs_expense_bar_chart.dart';
import 'package:christone/shared/widgets/charts/weekly_spending_bar_chart.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Deeper analysis of the same live data the Dashboard shows, filtered by the
/// shared [dashboardPeriodProvider].
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  static const double _bottomClearance = 96;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider);
    final period = ref.watch(dashboardPeriodProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: SafeArea(
        top: false,
        child: transactions.when(
          skipLoadingOnReload: true,
          skipLoadingOnRefresh: true,
          loading: () => ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [ShimmerLoading.detail()],
          ),
          error: (error, _) => ErrorState(
            error: error,
            onRetry: () => ref.invalidate(transactionsProvider),
          ),
          data: (list) => ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              _bottomClearance,
            ),
            children: [
              const PeriodSelector(),
              const SizedBox(height: AppSpacing.lg),
              if (list.isEmpty) ...[
                const EmptyState(
                  icon: Icons.insights_outlined,
                  title: 'Nothing to analyse yet',
                  message: 'Record a few transactions with the + button and your trends, '
                      'category breakdown and insights will build up here.',
                ),
                const SizedBox(height: AppSpacing.lg),
              ] else ...[
                const SectionHeader(title: 'Insights'),
                const SizedBox(height: AppSpacing.sm),
                AsyncSection<List<FinancialInsight>>(
                  value: ref.watch(financialInsightsProvider),
                  data: (insights) => insights.isEmpty
                      ? const EmptyState(
                          icon: Icons.lightbulb_outline_rounded,
                          message: 'No insights for this period yet.',
                        )
                      : Column(
                          children: [
                            for (final insight in insights)
                              Padding(
                                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                child: InsightCard(insight: insight),
                              ),
                          ],
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Income vs expense (last 6 months)'),
                const SizedBox(height: AppSpacing.sm),
                AsyncSection<List<MonthlyTotals>>(
                  value: ref.watch(monthlyTotalsProvider),
                  data: (months) => _ChartCard(child: IncomeVsExpenseBarChart(data: months)),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(title: 'Weekly spending (last 8 weeks)'),
                const SizedBox(height: AppSpacing.sm),
                AsyncSection<List<WeeklySpend>>(
                  value: ref.watch(weeklySpendingProvider),
                  data: (weeks) => _ChartCard(child: WeeklySpendingBarChart(data: weeks)),
                ),
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(title: 'Category breakdown (${period.label.toLowerCase()})'),
                const SizedBox(height: AppSpacing.sm),
                AsyncSection<PeriodSummary>(
                  value: ref.watch(periodSummaryProvider),
                  data: (summary) => _CategoryBreakdown(summary: summary),
                ),
                const SizedBox(height: AppSpacing.xl),
                AsyncSection<SemesterSummary>(
                  value: ref.watch(semesterSummaryProvider),
                  data: (semester) => _SemesterCard(summary: semester),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              const SectionHeader(title: 'Budget vs actual (this month)'),
              const SizedBox(height: AppSpacing.sm),
              const _BudgetVsActual(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final Widget child;

  const _ChartCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
        child: child,
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  final PeriodSummary summary;

  const _CategoryBreakdown({required this.summary});

  @override
  Widget build(BuildContext context) {
    final entries = summary.expenseByCategory.entries.where((e) => e.value > 0).toList();
    if (entries.isEmpty) {
      return const EmptyState(
        icon: Icons.category_outlined,
        message: 'No expenses recorded in this period.',
      );
    }
    final total = summary.expense;
    final palette = context.appColors.chartPalette;

    return Card(
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0)
              Divider(height: 1, indent: AppSpacing.lg, endIndent: AppSpacing.lg, color: context.colorScheme.outlineVariant),
            _CategoryRow(
              category: entries[i].key,
              amount: entries[i].value,
              share: total > 0 ? entries[i].value / total : 0,
              color: palette[entries[i].key.paletteIndex % palette.length],
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final TransactionCategory category;
  final double amount;
  final double share;
  final Color color;

  const _CategoryRow({
    required this.category,
    required this.amount,
    required this.share,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: context.isDarkMode ? 0.22 : 0.14),
            foregroundColor: color,
            child: Icon(category.icon, size: 18),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      amount.asCurrency,
                      style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        child: LinearProgressIndicator(
                          value: share.clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: context.colorScheme.surfaceContainerHighest,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '${(share * 100).toStringAsFixed(0)}%',
                        textAlign: TextAlign.end,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SemesterCard extends StatelessWidget {
  final SemesterSummary summary;

  const _SemesterCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final rangeEnd = summary.range.end.subtract(const Duration(days: 1));
    return GradientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.school_outlined, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  summary.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${summary.range.start.formattedShort} to ${rangeEnd.formatted}'
            ' • ${summary.transactionCount} ${summary.transactionCount == 1 ? 'transaction' : 'transactions'}',
            style: context.textTheme.bodySmall?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(child: _SemesterFigure(label: 'Income', value: summary.income)),
              Expanded(child: _SemesterFigure(label: 'Expenses', value: summary.expense)),
              Expanded(child: _SemesterFigure(label: 'Savings', value: summary.savings, signed: true)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SemesterFigure extends StatelessWidget {
  final String label;
  final double value;
  final bool signed;

  const _SemesterFigure({required this.label, required this.value, this.signed = false});

  @override
  Widget build(BuildContext context) {
    final text = signed && value < 0 ? '-${value.abs().asCurrency}' : value.asCurrency;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textTheme.labelSmall?.copyWith(color: Colors.white70)),
        const SizedBox(height: AppSpacing.xxs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            text,
            style: context.textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// Month-to-date spend against the monthly budget, and month-to-date food
/// spend against the weekly meal budget scaled to a month. Nothing is
/// assumed: a missing budget is shown as exactly that.
class _BudgetVsActual extends ConsumerWidget {
  const _BudgetVsActual();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeklyMealBudget = ref.watch(weeklyMealBudgetProvider);
    return AsyncSection<MonthSummary>(
      value: ref.watch(monthSummaryProvider),
      data: (summary) {
        final hasMealBudget = weeklyMealBudget != null && weeklyMealBudget > 0;
        final monthlyFoodBudget = hasMealBudget ? weeklyMealBudget * AppConstants.weeksPerMonth : null;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BudgetLine(
                  title: 'Overall spending',
                  icon: Icons.account_balance_wallet_outlined,
                  spent: summary.expense,
                  budget: summary.monthlyBudget,
                  missingLabel: 'No monthly budget set',
                  caption: summary.hasBudget
                      ? (summary.isOverBudget
                          ? '${(summary.expense - summary.monthlyBudget!).asCurrency} over budget'
                          : '${summary.remainingBudget!.asCurrency} left this month')
                      : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                Divider(height: 1, color: context.colorScheme.outlineVariant),
                const SizedBox(height: AppSpacing.lg),
                _BudgetLine(
                  title: 'Food spending',
                  icon: Icons.restaurant_outlined,
                  spent: summary.foodExpense,
                  budget: monthlyFoodBudget,
                  missingLabel: 'No weekly meal budget set',
                  caption: hasMealBudget
                      ? '${weeklyMealBudget.asCurrency} per week, about ${monthlyFoodBudget!.asCurrency} a month'
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BudgetLine extends StatelessWidget {
  final String title;
  final IconData icon;
  final double spent;
  final double? budget;
  final String missingLabel;
  final String? caption;

  const _BudgetLine({
    required this.title,
    required this.icon,
    required this.spent,
    required this.budget,
    required this.missingLabel,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    final hasBudget = budget != null && budget! > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: context.colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              spent.asCurrency,
              style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (hasBudget) ...[
          BudgetUsageBar(spent: spent, budget: budget!),
          if (caption != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              caption!,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ] else
          Row(
            children: [
              Expanded(
                child: Text(
                  missingLabel,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.pushNamed(RouteNames.settings),
                child: const Text('Set budget'),
              ),
            ],
          ),
      ],
    );
  }
}
