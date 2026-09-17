import 'dart:developer' as developer;

import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/features/dashboard/domain/services/financial_insight_service.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/dashboard/presentation/widgets/async_section.dart';
import 'package:christone/features/dashboard/presentation/widgets/insight_card.dart';
import 'package:christone/features/dashboard/presentation/widgets/monthly_budget_card.dart';
import 'package:christone/features/dashboard/presentation/widgets/period_selector.dart';
import 'package:christone/features/dashboard/presentation/widgets/period_summary_tiles.dart';
import 'package:christone/features/dashboard/presentation/widgets/savings_goals_summary_card.dart';
import 'package:christone/features/dashboard/presentation/widgets/transaction_tile.dart';
import 'package:christone/shared/widgets/charts/category_donut_chart.dart';
import 'package:christone/shared/widgets/charts/spending_trend_chart.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:christone/shared/widgets/modals/transaction_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Financial overview for the selected period. Every figure comes from the
/// live transaction stream; the shell's centre button is the only way to add
/// a transaction, so this screen carries no FAB of its own.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  /// Space for the docked centre button and bottom bar of the shell.
  static const double _bottomClearance = 96;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(transactionsProvider);
    ref.invalidate(savingsGoalsProvider);
    try {
      await ref.read(transactionsProvider.future);
    } catch (e, st) {
      // The section error states already show this; nothing else to surface.
      developer.log('Dashboard refresh failed', error: e, stackTrace: st, name: 'christone');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Analytics',
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () => context.pushNamed(RouteNames.analytics),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: transactions.when(
            skipLoadingOnReload: true,
            skipLoadingOnRefresh: true,
            loading: () => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                ShimmerLoading.card(),
                const SizedBox(height: AppSpacing.lg),
                ShimmerLoading.list(count: 3),
              ],
            ),
            error: (error, _) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                ErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(transactionsProvider),
                ),
              ],
            ),
            data: (list) => list.isEmpty
                ? const _EmptyDashboard(bottomClearance: _bottomClearance)
                : const _DashboardBody(bottomClearance: _bottomClearance),
          ),
        ),
      ),
    );
  }
}

class _EmptyDashboard extends StatelessWidget {
  final double bottomClearance;

  const _EmptyDashboard({required this.bottomClearance});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, bottomClearance),
      children: const [
        EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Your dashboard is ready',
          message:
              'Tap the + button below to record your first expense or income. '
              'Once you do, your spending trends, category breakdown and insights will appear here.',
        ),
        MonthlyBudgetCard(),
        SizedBox(height: AppSpacing.lg),
        SavingsGoalsSummaryCard(),
      ],
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  final double bottomClearance;

  const _DashboardBody({required this.bottomClearance});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(dashboardPeriodProvider);
    final periodSummary = ref.watch(periodSummaryProvider);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, bottomClearance),
      children: [
        const PeriodSelector(),
        const SizedBox(height: AppSpacing.lg),
        AsyncSection<PeriodSummary>(
          value: periodSummary,
          data: (summary) => PeriodSummaryTiles(summary: summary, period: period),
        ),
        const SizedBox(height: AppSpacing.lg),
        const MonthlyBudgetCard(),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeader(title: 'Spending by category'),
        const SizedBox(height: AppSpacing.sm),
        AsyncSection<PeriodSummary>(
          value: periodSummary,
          data: (summary) => Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: CategoryDonutChart(
                data: summary.expenseByCategory,
                centerLabel: 'Spent',
                emptyMessage: 'No expenses recorded for ${period.label.toLowerCase()}.',
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeader(title: '7-day trend'),
        const SizedBox(height: AppSpacing.sm),
        AsyncSection<List<DailySpend>>(
          value: ref.watch(dailySpendingProvider),
          data: (daily) => Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
              child: SpendingTrendChart(data: daily),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(
          title: 'Recent transactions',
          actionLabel: 'See all',
          onAction: () => context.pushNamed(RouteNames.transactions),
        ),
        const SizedBox(height: AppSpacing.sm),
        AsyncSection<List<Transaction>>(
          value: ref.watch(recentTransactionsProvider),
          loading: ShimmerLoading.list(count: 3),
          data: (recent) => _RecentTransactions(transactions: recent),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(
          title: 'Insights',
          actionLabel: 'See all',
          onAction: () => context.pushNamed(RouteNames.analytics),
        ),
        const SizedBox(height: AppSpacing.sm),
        AsyncSection<List<FinancialInsight>>(
          value: ref.watch(financialInsightsProvider),
          data: (insights) => insights.isEmpty
              ? const EmptyState(
                  icon: Icons.lightbulb_outline_rounded,
                  message: 'Insights appear once there is activity in the selected period.',
                )
              : Column(
                  children: [
                    for (final insight in insights.take(2))
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: InsightCard(insight: insight),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        const SavingsGoalsSummaryCard(),
      ],
    );
  }
}

class _RecentTransactions extends StatelessWidget {
  final List<Transaction> transactions;

  const _RecentTransactions({required this.transactions});

  Future<void> _edit(BuildContext context, Transaction transaction) async {
    final saved = await showTransactionModal(context, existing: transaction);
    if (saved && context.mounted) AppSnackbar.showSuccess(context, 'Transaction updated');
  }

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        message: 'Tap + below to record a transaction.',
      );
    }
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < transactions.length; i++) ...[
            if (i > 0)
              Divider(height: 1, indent: AppSpacing.lg, endIndent: AppSpacing.lg, color: context.colorScheme.outlineVariant),
            TransactionTile(
              transaction: transactions[i],
              onTap: () => _edit(context, transactions[i]),
            ),
          ],
        ],
      ),
    );
  }
}
