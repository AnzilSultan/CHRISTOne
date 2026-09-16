import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/config/theme/app_colors.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/shared/widgets/cards/gradient_card.dart';
import 'package:christone/shared/widgets/charts/category_pie_chart.dart';
import 'package:christone/shared/widgets/charts/spending_line_chart.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';

import '../../domain/entities/transaction.dart' as entity;
import '../providers/dashboard_provider.dart';
import '../providers/firebase_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final netBalanceAsync = ref.watch(netBalanceProvider);
    final incomeAsync = ref.watch(totalIncomeProvider);
    final expenseAsync = ref.watch(totalExpenseProvider);
    final transactionsAsync = ref.watch(recentTransactionsProvider);
    final spendingByCategoryAsync = ref.watch(spendingByCategoryProvider);
    final dailySpendingAsync = ref.watch(dailySpendingProvider);
    final selectedPeriod = ref.watch(selectedPeriodProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Providers are auto-updating streams, but we can invalidate if needed
          },
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: AppSpacing.edgeInsetsAllNormal,
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Header & Balance Card
                    _buildBalanceCard(context, netBalanceAsync, incomeAsync, expenseAsync)
                        .animate()
                        .fade(duration: AppAnimations.normal)
                        .slideY(begin: 0.1, end: 0, curve: AppAnimations.entranceCurve),

                    AppSpacing.gapNormal,

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: SectionHeader(
                            title: 'Spending Overview',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: _buildPeriodChips(ref, selectedPeriod),
                        ),
                      ],
                    )
                        .animate()
                        .fade(duration: AppAnimations.normal, delay: 100.ms)
                        .slideX(begin: 0.1, end: 0, curve: AppAnimations.entranceCurve),
                    
                    AppSpacing.gapSmall,
                    
                    SizedBox(
                      height: 200,
                      child: dailySpendingAsync.when(
                        data: (dailyData) {
                          if (dailyData.every((e) => e.value == 0)) {
                            return const EmptyState(message: 'No recent spending', icon: Icons.show_chart);
                          }
                          final spots = dailyData.map((e) => FlSpot(e.key.toDouble(), e.value)).toList();
                          return SpendingLineChart(spots: spots);
                        },
                        loading: () => ShimmerLoading.card(),
                        error: (err, _) => const Center(child: Text('Failed to load chart')),
                      ),
                    ).animate().fade(duration: AppAnimations.normal, delay: 150.ms),

                    AppSpacing.gapNormal,

                    // Category Distribution
                    const SectionHeader(
                      title: 'By Category',
                    ).animate().fade(duration: AppAnimations.normal, delay: 200.ms),
                    
                    AppSpacing.gapSmall,
                    
                    spendingByCategoryAsync.when(
                      data: (data) {
                        if (data.isEmpty) {
                          return const EmptyState(message: 'No categorical spending', icon: Icons.pie_chart_outline);
                        }
                        
                        final sections = data.entries.map((e) {
                          // Find the color from category name if possible
                          final cat = entity.TransactionCategory.values.firstWhere(
                            (c) => c.displayName == e.key,
                            orElse: () => entity.TransactionCategory.other
                          );
                          
                          return PieChartSection(
                            label: e.key,
                            value: e.value,
                            color: cat.categoryColor(context),
                          );
                        }).toList();
                        
                        return CategoryPieChart(sections: sections);
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (err, stack) => Center(child: Text('Error: $err')),
                    ).animate().fade(duration: AppAnimations.normal, delay: 250.ms),

                    AppSpacing.gapNormal,

                    // Recent Transactions
                    SectionHeader(
                      title: 'Recent Transactions',
                      actionLabel: 'See All',
                      onAction: () => context.pushNamed(RouteNames.transactions),
                    ).animate().fade(duration: AppAnimations.normal, delay: 300.ms),
                    
                    AppSpacing.gapSmall,
                    
                    transactionsAsync.when(
                      data: (transactions) {
                        if (transactions.isEmpty) {
                          return const EmptyState(
                            icon: Icons.receipt_long,
                            title: 'No Transactions',
                            message: 'Your recent transactions will appear here',
                          );
                        }
                        
                        final recent = transactions.take(5).toList();
                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: recent.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (context, index) {
                            final t = recent[index];
                            return _buildTransactionTile(context, t)
                                .animate()
                                .fade(duration: AppAnimations.normal, delay: (350 + (index * 50)).ms)
                                .slideX(begin: 0.1, end: 0, curve: AppAnimations.entranceCurve);
                          },
                        );
                      },
                      loading: () => ShimmerLoading.list(count: 3),
                      error: (err, stack) => Center(child: Text('Error: $err')),
                    ),
                    
                    // Extra space for FAB and Bottom Nav
                    const SizedBox(height: 140),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.pushNamed(RouteNames.addTransaction),
        child: const Icon(Icons.add),
      ).animate().scale(delay: 500.ms, curve: AppAnimations.entranceCurve),
    );
  }

  Widget _buildBalanceCard(
    BuildContext context, 
    AsyncValue<double> netBalance, 
    AsyncValue<double> income, 
    AsyncValue<double> expense
  ) {
    return GradientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Balance',
            style: context.textTheme.titleMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
          AppSpacing.gapSmall,
          netBalance.when(
            data: (val) => Text(
              val.asCurrency,
              style: context.textTheme.headlineLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            loading: () => SizedBox(width: 150, height: 40, child: ShimmerLoading.card()),
            error: (_, __) => const Text('Error', style: TextStyle(color: Colors.white)),
          ),
          AppSpacing.gapNormal,
          Row(
            children: [
              Expanded(
                child: _buildIncomeExpenseItem(
                  context, 
                  'Income', 
                  income, 
                  Icons.arrow_downward, 
                  Colors.greenAccent,
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white30),
              Expanded(
                child: _buildIncomeExpenseItem(
                  context, 
                  'Expense', 
                  expense, 
                  Icons.arrow_upward, 
                  Colors.redAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeExpenseItem(
    BuildContext context, 
    String label, 
    AsyncValue<double> value, 
    IconData icon, 
    Color color
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: Colors.white70)),
          ],
        ),
        const SizedBox(height: 4),
        value.when(
          data: (val) => Text(
            val.asCurrencyCompact,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          loading: () => SizedBox(width: 60, height: 20, child: ShimmerLoading.card()),
          error: (_, __) => const Text('Error', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildPeriodChips(WidgetRef ref, String selectedPeriod) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: [
        'This Week',
        'This Month'
      ].map((period) {
        final isSelected = selectedPeriod == period;
        return FilterChip(
          label: Text(period, style: const TextStyle(fontSize: 12)),
          selected: isSelected,
          onSelected: (_) => ref.read(selectedPeriodProvider.notifier).state = period,
          visualDensity: VisualDensity.compact,
        );
      }).toList(),
    );
  }

  Widget _buildTransactionTile(BuildContext context, entity.Transaction transaction) {
    final isIncome = transaction.type == entity.TransactionType.income;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: transaction.category.categoryColor(context).withValues(alpha: 0.2),
        child: Icon(
          transaction.category.icon,
          color: transaction.category.categoryColor(context),
        ),
      ),
      title: Text(transaction.title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(transaction.date.formatted),
      trailing: Text(
        '${isIncome ? '+' : '-'}${transaction.amount.asCurrency}',
        style: TextStyle(
          color: isIncome ? AppColors.success : AppColors.error,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }
}
