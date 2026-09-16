import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';

enum InsightTone { positive, warning, info }

class FinancialInsight {
  final String title;
  final String message;
  final InsightTone tone;

  const FinancialInsight({
    required this.title,
    required this.message,
    required this.tone,
  });

  /// Kept for older call sites that compare on a string.
  String get type => tone.name;
}

/// Rule-based, data-driven recommendations. Every sentence is derived from the
/// caller's real transactions and budget; nothing here is invented.
class FinancialInsightService {
  static List<FinancialInsight> generateInsights({
    required List<Transaction> transactions,
    required double? monthlyBudget,
    required double totalIncome,
    required double totalExpense,
    double? weeklyMealBudget,
    DateTime? now,
  }) {
    final insights = <FinancialInsight>[];

    if (transactions.isEmpty) {
      insights.add(const FinancialInsight(
        title: 'Start tracking',
        message:
            'Record your daily campus expenses and income to unlock personalised insights.',
        tone: InsightTone.info,
      ));
      return insights;
    }

    // 1. Savings and cash flow
    if (totalIncome > 0) {
      final savings = totalIncome - totalExpense;
      final savingsRate = (savings / totalIncome) * 100;
      if (savingsRate >= 20) {
        insights.add(FinancialInsight(
          title: 'Strong savings rate',
          message:
              'You kept ${savingsRate.toStringAsFixed(0)}% of your income this period (${savings.asCurrency} saved). Excellent discipline.',
          tone: InsightTone.positive,
        ));
      } else if (savingsRate > 0) {
        insights.add(FinancialInsight(
          title: 'Modest savings',
          message:
              'You are saving ${savingsRate.toStringAsFixed(0)}% of your income. Trimming non-essential spending could push this past 20%.',
          tone: InsightTone.info,
        ));
      } else {
        insights.add(FinancialInsight(
          title: 'Spending exceeds income',
          message:
              'Expenses are ${(totalExpense - totalIncome).asCurrency} higher than your recorded income this period.',
          tone: InsightTone.warning,
        ));
      }
    } else if (totalExpense > 0) {
      insights.add(FinancialInsight(
        title: 'No income recorded',
        message:
            'You have recorded ${totalExpense.asCurrency} in expenses but no income this period. Add allowances or stipends so savings can be tracked.',
        tone: InsightTone.info,
      ));
    }

    // 2. Top expense category
    final byCategory = FinancialCalculator.byCategory(transactions, TransactionType.expense);
    if (byCategory.isNotEmpty && totalExpense > 0) {
      final top = byCategory.entries.first;
      final share = (top.value / totalExpense) * 100;
      insights.add(FinancialInsight(
        title: 'Top spend: ${top.key.displayName}',
        message:
            '${top.key.displayName} is your largest category at ${top.value.asCurrency} (${share.toStringAsFixed(0)}% of expenses).',
        tone: share > 50 ? InsightTone.warning : InsightTone.info,
      ));
    }

    // 3. Budget benchmark (month-to-date against the monthly budget)
    if (monthlyBudget != null && monthlyBudget > 0) {
      final monthRange = FinancialCalculator.monthRange(now ?? DateTime.now());
      final monthExpense = FinancialCalculator.sumOf(
        FinancialCalculator.inRange(transactions, monthRange),
        TransactionType.expense,
      );
      final usage = (monthExpense / monthlyBudget) * 100;
      if (usage > 100) {
        insights.add(FinancialInsight(
          title: 'Over budget',
          message:
              'You have spent ${monthExpense.asCurrency}, which is ${(monthExpense - monthlyBudget).asCurrency} over your ${monthlyBudget.asCurrency} monthly budget.',
          tone: InsightTone.warning,
        ));
      } else if (usage >= 80) {
        insights.add(FinancialInsight(
          title: 'Budget alert',
          message:
              'You have used ${usage.toStringAsFixed(0)}% of your monthly budget (${monthExpense.asCurrency} of ${monthlyBudget.asCurrency}).',
          tone: InsightTone.warning,
        ));
      } else {
        insights.add(FinancialInsight(
          title: 'Budget on track',
          message:
              '${(monthlyBudget - monthExpense).asCurrency} of your monthly budget is still available.',
          tone: InsightTone.positive,
        ));
      }
    }

    // 4. Food spending against the weekly meal budget
    if (weeklyMealBudget != null && weeklyMealBudget > 0) {
      final weekRange = FinancialCalculator.weekRange(now ?? DateTime.now());
      final foodThisWeek = FinancialCalculator.foodSpendInRange(transactions, weekRange);
      if (foodThisWeek > weeklyMealBudget) {
        insights.add(FinancialInsight(
          title: 'Meal budget exceeded',
          message:
              'Food spending this week is ${foodThisWeek.asCurrency}, above your ${weeklyMealBudget.asCurrency} meal budget. Check the budget-friendly combos in Meals.',
          tone: InsightTone.warning,
        ));
      } else if (foodThisWeek > 0) {
        insights.add(FinancialInsight(
          title: 'Meals within budget',
          message:
              'You have spent ${foodThisWeek.asCurrency} of your ${weeklyMealBudget.asCurrency} weekly meal budget.',
          tone: InsightTone.positive,
        ));
      }
    }

    return insights;
  }
}
