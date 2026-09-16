import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:christone/shared/widgets/charts/budget_bar_chart.dart';
import 'package:christone/shared/widgets/charts/spending_line_chart.dart';
import 'package:christone/shared/widgets/cards/info_card.dart';
import 'package:christone/shared/widgets/cards/gradient_card.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:fl_chart/fl_chart.dart';

import '../providers/firebase_providers.dart';
import '../providers/dashboard_provider.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  String _selectedPeriod = 'This Month';

  @override
  Widget build(BuildContext context) {
    final spendingByCategoryAsync = ref.watch(spendingByCategoryProvider);
    final budgetAsync = ref.watch(currentBudgetProvider);
    final dailySpendingAsync = ref.watch(dailySpendingProvider);
    final insightsAsync = ref.watch(financialInsightsProvider);
    final semesterSummaryAsync = ref.watch(semesterSummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics & Insights'),
        actions: [
          PopupMenuButton<String>(
            initialValue: _selectedPeriod,
            onSelected: (value) {
              setState(() => _selectedPeriod = value);
              ref.read(selectedPeriodProvider.notifier).state = value;
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'This Week', child: Text('This Week')),
              PopupMenuItem(value: 'This Month', child: Text('This Month')),
              PopupMenuItem(value: 'Last 30 Days', child: Text('Last 30 Days')),
              PopupMenuItem(value: 'This Semester', child: Text('This Semester')),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.edgeInsetsAllNormal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dynamic Financial Insights (AN S2 12)
            insightsAsync.when(
              data: (insights) {
                if (insights.isEmpty) return const SizedBox.shrink();
                final topInsight = insights.first;
                return InfoCard(
                  title: topInsight.title,
                  value: topInsight.message,
                  icon: topInsight.type == 'warning'
                      ? Icons.warning_amber_rounded
                      : (topInsight.type == 'positive' ? Icons.check_circle_outline : Icons.lightbulb_outline),
                  iconColor: topInsight.type == 'warning'
                      ? Colors.orange
                      : (topInsight.type == 'positive' ? Colors.green : Colors.blue),
                ).animate().fade(duration: AppAnimations.normal).slideY(begin: 0.1, end: 0);
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            
            AppSpacing.gapNormal,

            // Semester-wise Financial Summary (AN S2 10)
            semesterSummaryAsync.when(
              data: (sem) {
                return GradientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            sem.semesterName,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text('Semester Term', style: TextStyle(color: Colors.white, fontSize: 11)),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.normal),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildSemStat('Income', sem.totalIncome),
                          _buildSemStat('Expenses', sem.totalExpense),
                          _buildSemStat('Net Savings', sem.savings, isHighlight: true),
                        ],
                      ),
                    ],
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),

            AppSpacing.gapNormal,

            // Trend Chart
            const SectionHeader(title: 'Spending Trend (Last 7 Days)').animate().fade(delay: 100.ms),
            AppSpacing.gapSmall,
            SizedBox(
              height: 200,
              child: dailySpendingAsync.when(
                data: (daily) {
                  if (daily.every((e) => e.value == 0)) {
                    return const EmptyState(message: 'No spending this week', icon: Icons.show_chart);
                  }
                  final spots = daily.map((e) => FlSpot(e.key.toDouble(), e.value)).toList();
                  return SpendingLineChart(spots: spots);
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
              ),
            ).animate().fade(delay: 150.ms),

            AppSpacing.gapNormal,

            // Budget vs Actual
            SectionHeader(title: 'Budget vs Actual ($_selectedPeriod)').animate().fade(delay: 200.ms),
            AppSpacing.gapSmall,
            SizedBox(
              height: 250,
              child: budgetAsync.when(
                data: (budget) => spendingByCategoryAsync.when(
                  data: (spending) {
                    if (spending.isEmpty) return const EmptyState(message: 'No spending in this period', icon: Icons.pie_chart_outline);
                    
                    final groups = spending.entries.map((e) {
                      final catName = e.key;
                      final planned = budget.categoryBudgets[catName] ?? 1000.0;
                      
                      return BarGroup(
                        label: catName,
                        planned: planned.toDouble(),
                        actual: e.value,
                      );
                    }).toList();
                    
                    return BudgetBarChart(groups: groups);
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error: $err')),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
              ),
            ).animate().fade(delay: 250.ms),
            
            AppSpacing.gapNormal,
            
            // Top Categories
            SectionHeader(title: 'Category Breakdown ($_selectedPeriod)').animate().fade(delay: 300.ms),
            AppSpacing.gapSmall,
            
            spendingByCategoryAsync.when(
              data: (spending) {
                if (spending.isEmpty) return const EmptyState(message: 'No transactions in this period', icon: Icons.category_outlined);
                
                final sortedEntries = spending.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value));
                  
                final total = sortedEntries.fold(0.0, (sum, e) => sum + e.value);
                
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sortedEntries.length.clamp(0, 8),
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final e = sortedEntries[index];
                    final catName = e.key;
                    
                    final percent = total > 0 ? (e.value / total) : 0.0;
                    
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: _getCategoryColor(catName).withValues(alpha: 0.2),
                        child: Icon(_getCategoryIcon(catName), color: _getCategoryColor(catName)),
                      ),
                      title: Text(catName),
                      subtitle: LinearProgressIndicator(
                        value: percent,
                        backgroundColor: context.colorScheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(_getCategoryColor(catName)),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            e.value.asCurrency,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            percent.asPercentage,
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                  },
                ).animate().fade(delay: 350.ms);
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSemStat(String label, double amount, {bool isHighlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 2),
        Text(
          '${AppConstants.currencySymbol}${amount.toStringAsFixed(0)}',
          style: TextStyle(
            color: isHighlight ? (amount >= 0 ? Colors.greenAccent : Colors.redAccent) : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food': return Colors.orange;
      case 'transport': return Colors.blue;
      case 'entertainment':
      case 'leisure': return Colors.purple;
      case 'education':
      case 'academics': return Colors.teal;
      case 'shopping': return Colors.pink;
      case 'utilities': return Colors.amber;
      case 'income': return Colors.green;
      default: return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food': return Icons.restaurant;
      case 'transport': return Icons.directions_car;
      case 'entertainment':
      case 'leisure': return Icons.movie;
      case 'education':
      case 'academics': return Icons.school;
      case 'shopping': return Icons.shopping_bag;
      case 'utilities': return Icons.bolt;
      case 'income': return Icons.account_balance_wallet;
      default: return Icons.more_horiz;
    }
  }
}
