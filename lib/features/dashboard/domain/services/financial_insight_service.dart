import '../entities/transaction.dart';
import '../entities/budget.dart';

class FinancialInsight {
  final String title;
  final String message;
  final String type; // 'positive', 'warning', 'info'

  const FinancialInsight({
    required this.title,
    required this.message,
    required this.type,
  });
}

class FinancialInsightService {
  static List<FinancialInsight> generateInsights({
    required List<Transaction> transactions,
    required Budget? budget,
    required double totalIncome,
    required double totalExpense,
  }) {
    final List<FinancialInsight> insights = [];

    if (transactions.isEmpty) {
      insights.add(
        const FinancialInsight(
          title: 'Start Tracking',
          message: 'Record your daily campus expenses and income to unlock personalized financial insights.',
          type: 'info',
        ),
      );
      return insights;
    }

    // 1. Savings & Cash Flow Insight
    if (totalIncome > 0) {
      final savings = totalIncome - totalExpense;
      final savingsRate = (savings / totalIncome) * 100;

      if (savingsRate >= 20) {
        insights.add(
          FinancialInsight(
            title: 'Strong Savings Rate',
            message: 'You have retained ${savingsRate.toStringAsFixed(1)}% of your income this period (₹${savings.toStringAsFixed(0)} saved). Excellent financial discipline!',
            type: 'positive',
          ),
        );
      } else if (savingsRate > 0) {
        insights.add(
          FinancialInsight(
            title: 'Modest Savings',
            message: 'You are saving ${savingsRate.toStringAsFixed(1)}% of your income. Aim to keep non-essential leisure expenses below 15% to boost savings.',
            type: 'info',
          ),
        );
      } else {
        insights.add(
          FinancialInsight(
            title: 'Spending Exceeds Income',
            message: 'Expenses are currently outpacing your recorded income by ₹${(totalExpense - totalIncome).toStringAsFixed(0)}. Consider reviewing discretionary spending.',
            type: 'warning',
          ),
        );
      }
    }

    // 2. Top Expense Category Analysis
    final Map<String, double> catTotals = {};
    for (final t in transactions) {
      if (t.type == TransactionType.expense) {
        catTotals[t.category.displayName] = (catTotals[t.category.displayName] ?? 0.0) + t.amount;
      }
    }

    if (catTotals.isNotEmpty && totalExpense > 0) {
      final sorted = catTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      final topCat = sorted.first;
      final topPercent = (topCat.value / totalExpense) * 100;

      insights.add(
        FinancialInsight(
          title: 'Top Expenditure: ${topCat.key}',
          message: '${topCat.key} is your largest expense category at ₹${topCat.value.toStringAsFixed(0)} (${topPercent.toStringAsFixed(0)}% of total expenses).',
          type: topPercent > 50 ? 'warning' : 'info',
        ),
      );
    }

    // 3. Budget Benchmark Analysis
    if (budget != null && budget.totalBudget > 0) {
      final budgetUtilization = (totalExpense / budget.totalBudget) * 100;

      if (budgetUtilization > 90) {
        insights.add(
          FinancialInsight(
            title: 'Budget Alert',
            message: 'You have consumed ${budgetUtilization.toStringAsFixed(0)}% of your monthly budget (₹${totalExpense.toStringAsFixed(0)} of ₹${budget.totalBudget.toStringAsFixed(0)}).',
            type: 'warning',
          ),
        );
      } else if (budgetUtilization <= 70) {
        insights.add(
          FinancialInsight(
            title: 'Budget on Track',
            message: 'You are well within your monthly allocation with ₹${(budget.totalBudget - totalExpense).toStringAsFixed(0)} remaining buffer.',
            type: 'positive',
          ),
        );
      }
    }

    return insights;
  }
}
