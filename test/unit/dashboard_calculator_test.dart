import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/features/dashboard/domain/services/financial_insight_service.dart';
import 'package:flutter_test/flutter_test.dart';

Transaction _tx({
  required DateTime date,
  required double amount,
  TransactionType type = TransactionType.expense,
  TransactionCategory? category,
  String id = '',
}) {
  return Transaction(
    id: id.isEmpty ? '${type.name}-${date.toIso8601String()}-$amount' : id,
    userId: 'u1',
    type: type,
    amount: amount,
    category: category ?? (type == TransactionType.income ? TransactionCategory.allowance : TransactionCategory.others),
    title: 'tx',
    date: date,
  );
}

void main() {
  // Wednesday 16 September 2026, mid-afternoon.
  final now = DateTime(2026, 9, 16, 15, 30);

  group('FinancialCalculator ranges', () {
    test('weekRange starts on Monday and ends on the following Monday (exclusive)', () {
      final range = FinancialCalculator.weekRange(now);
      expect(range.start, DateTime(2026, 9, 14));
      expect(range.end, DateTime(2026, 9, 21));
      expect(range.contains(DateTime(2026, 9, 20, 23, 59)), isTrue);
      expect(range.contains(DateTime(2026, 9, 21)), isFalse);
    });

    test('weekRange on a Sunday still belongs to the week that began the previous Monday', () {
      final range = FinancialCalculator.weekRange(DateTime(2026, 9, 20, 22));
      expect(range.start, DateTime(2026, 9, 14));
      expect(range.end, DateTime(2026, 9, 21));
    });

    test('weekRange on a Monday starts that day', () {
      final range = FinancialCalculator.weekRange(DateTime(2026, 9, 14, 8));
      expect(range.start, DateTime(2026, 9, 14));
    });

    test('weekRange crosses a month boundary', () {
      final range = FinancialCalculator.weekRange(DateTime(2026, 10, 1));
      expect(range.start, DateTime(2026, 9, 28));
      expect(range.end, DateTime(2026, 10, 5));
    });

    test('monthRange handles December to January', () {
      final range = FinancialCalculator.monthRange(DateTime(2026, 12, 15));
      expect(range.start, DateTime(2026, 12, 1));
      expect(range.end, DateTime(2027, 1, 1));
    });

    test('monthRange for January', () {
      final range = FinancialCalculator.monthRange(DateTime(2027, 1, 31, 23));
      expect(range.start, DateTime(2027, 1, 1));
      expect(range.end, DateTime(2027, 2, 1));
    });

    test('semesterRange: Monsoon runs July to January of next year', () {
      final range = FinancialCalculator.semesterRange(now);
      expect(range.start, DateTime(2026, 7, 1));
      expect(range.end, DateTime(2027, 1, 1));
      expect(FinancialCalculator.semesterName(now), 'Monsoon Semester 2026');
    });

    test('semesterRange: Spring runs January to July', () {
      final march = DateTime(2026, 3, 10);
      final range = FinancialCalculator.semesterRange(march);
      expect(range.start, DateTime(2026, 1, 1));
      expect(range.end, DateTime(2026, 7, 1));
      expect(FinancialCalculator.semesterName(march), 'Spring Semester 2026');
    });

    test('semester boundary: 30 June is Spring, 1 July is Monsoon', () {
      expect(FinancialCalculator.semesterRange(DateTime(2026, 6, 30)).end, DateTime(2026, 7, 1));
      expect(FinancialCalculator.semesterRange(DateTime(2026, 7, 1)).start, DateTime(2026, 7, 1));
    });

    test('last30Days ends at the start of tomorrow and spans exactly 30 days', () {
      final range = FinancialCalculator.rangeFor(DashboardPeriod.last30Days, now);
      expect(range.end, DateTime(2026, 9, 17));
      expect(range.start, DateTime(2026, 8, 18));
      expect(range.end.difference(range.start).inDays, 30);
      expect(range.contains(DateTime(2026, 8, 18)), isTrue);
      expect(range.contains(DateTime(2026, 8, 17, 23, 59)), isFalse);
      expect(range.contains(DateTime(2026, 9, 16, 23, 59)), isTrue);
    });

    test('rangeFor maps every period', () {
      expect(FinancialCalculator.rangeFor(DashboardPeriod.thisWeek, now).start, DateTime(2026, 9, 14));
      expect(FinancialCalculator.rangeFor(DashboardPeriod.thisMonth, now).start, DateTime(2026, 9, 1));
      expect(FinancialCalculator.rangeFor(DashboardPeriod.thisSemester, now).start, DateTime(2026, 7, 1));
    });

    test('future-dated transactions fall outside last30Days and today buckets', () {
      final tomorrow = _tx(date: DateTime(2026, 9, 17, 9), amount: 500);
      final today = _tx(date: DateTime(2026, 9, 16, 9), amount: 100);
      final last30 = FinancialCalculator.inRange(
        [tomorrow, today],
        FinancialCalculator.rangeFor(DashboardPeriod.last30Days, now),
      );
      expect(last30, [today]);

      final daily = FinancialCalculator.dailySpending([tomorrow, today], now);
      expect(daily.last.day, DateTime(2026, 9, 16));
      expect(daily.last.amount, 100);
      expect(daily.fold(0.0, (s, d) => s + d.amount), 100);
    });
  });

  group('FinancialCalculator aggregation', () {
    test('sumOf only counts the requested type', () {
      final txs = [
        _tx(date: now, amount: 100),
        _tx(date: now, amount: 250, type: TransactionType.income),
        _tx(date: now, amount: 40),
      ];
      expect(FinancialCalculator.sumOf(txs, TransactionType.expense), 140);
      expect(FinancialCalculator.sumOf(txs, TransactionType.income), 250);
    });

    test('byCategory sums per category and orders descending', () {
      final txs = [
        _tx(date: now, amount: 100, category: TransactionCategory.transport),
        _tx(date: now, amount: 300, category: TransactionCategory.food),
        _tx(date: now, amount: 200, category: TransactionCategory.food),
        _tx(date: now, amount: 150, category: TransactionCategory.shopping),
        _tx(date: now, amount: 999, type: TransactionType.income, category: TransactionCategory.salary),
      ];
      final map = FinancialCalculator.byCategory(txs, TransactionType.expense);
      expect(map.keys.toList(), [
        TransactionCategory.food,
        TransactionCategory.shopping,
        TransactionCategory.transport,
      ]);
      expect(map[TransactionCategory.food], 500);
      expect(map.containsKey(TransactionCategory.salary), isFalse);
    });

    test('dailySpending returns 7 buckets oldest first and ignores income', () {
      final txs = [
        _tx(date: DateTime(2026, 9, 16, 8), amount: 50),
        _tx(date: DateTime(2026, 9, 16, 20), amount: 25),
        _tx(date: DateTime(2026, 9, 10, 12), amount: 80),
        _tx(date: DateTime(2026, 9, 9, 12), amount: 999),
        _tx(date: DateTime(2026, 9, 15), amount: 1000, type: TransactionType.income),
      ];
      final daily = FinancialCalculator.dailySpending(txs, now);
      expect(daily.length, 7);
      expect(daily.first.day, DateTime(2026, 9, 10));
      expect(daily.first.amount, 80);
      expect(daily.last.day, DateTime(2026, 9, 16));
      expect(daily.last.amount, 75);
      expect(daily[5].amount, 0);
    });

    test('weeklySpending returns 8 Monday-keyed buckets oldest first', () {
      final txs = [
        _tx(date: DateTime(2026, 9, 16), amount: 120),
        _tx(date: DateTime(2026, 9, 20), amount: 30),
        _tx(date: DateTime(2026, 7, 27), amount: 60),
        _tx(date: DateTime(2026, 7, 26), amount: 500),
      ];
      final weekly = FinancialCalculator.weeklySpending(txs, now);
      expect(weekly.length, 8);
      expect(weekly.first.weekStart, DateTime(2026, 7, 27));
      expect(weekly.first.amount, 60);
      expect(weekly.last.weekStart, DateTime(2026, 9, 14));
      expect(weekly.last.amount, 150);
      expect(weekly.every((w) => w.weekStart.weekday == DateTime.monday), isTrue);
    });

    test('monthlyTotals returns 6 months including the current one across a year boundary', () {
      final feb = DateTime(2027, 2, 10);
      final txs = [
        _tx(date: DateTime(2026, 9, 5), amount: 100),
        _tx(date: DateTime(2026, 9, 6), amount: 400, type: TransactionType.income),
        _tx(date: DateTime(2027, 2, 1), amount: 70),
        _tx(date: DateTime(2026, 8, 31, 23, 59), amount: 5000),
      ];
      final totals = FinancialCalculator.monthlyTotals(txs, feb);
      expect(totals.length, 6);
      expect(totals.first.month, DateTime(2026, 9, 1));
      expect(totals.first.income, 400);
      expect(totals.first.expense, 100);
      expect(totals.first.net, 300);
      expect(totals.last.month, DateTime(2027, 2, 1));
      expect(totals.last.expense, 70);
      expect(totals.map((m) => m.expense).reduce((a, b) => a + b), 170);
    });

    test('monthSummary computes remaining, usage and over-budget', () {
      final txs = [
        _tx(date: DateTime(2026, 9, 2), amount: 3000, category: TransactionCategory.food),
        _tx(date: DateTime(2026, 9, 3), amount: 1500),
        _tx(date: DateTime(2026, 9, 1), amount: 8000, type: TransactionType.income),
        _tx(date: DateTime(2026, 8, 31), amount: 700),
      ];
      final summary = FinancialCalculator.monthSummary(txs, monthlyBudget: 5000, now: now);
      expect(summary.income, 8000);
      expect(summary.expense, 4500);
      expect(summary.foodExpense, 3000);
      expect(summary.savings, 3500);
      expect(summary.transactionCount, 3);
      expect(summary.hasBudget, isTrue);
      expect(summary.remainingBudget, 500);
      expect(summary.budgetUsage, closeTo(0.9, 1e-9));
      expect(summary.isOverBudget, isFalse);

      final over = FinancialCalculator.monthSummary(txs, monthlyBudget: 4000, now: now);
      expect(over.isOverBudget, isTrue);
      expect(over.remainingBudget, -500);
      expect(over.budgetUsage, closeTo(1.125, 1e-9));
    });

    test('monthSummary treats a missing or zero budget as no budget', () {
      final none = FinancialCalculator.monthSummary(const [], monthlyBudget: null, now: now);
      expect(none.hasBudget, isFalse);
      expect(none.remainingBudget, isNull);
      expect(none.budgetUsage, isNull);
      expect(none.isEmpty, isTrue);

      final zero = FinancialCalculator.monthSummary(const [], monthlyBudget: 0, now: now);
      expect(zero.hasBudget, isFalse);
      expect(zero.monthlyBudget, isNull);
    });

    test('foodSpendInRange counts only food expenses inside the range', () {
      final range = FinancialCalculator.weekRange(now);
      final txs = [
        _tx(date: DateTime(2026, 9, 15), amount: 120, category: TransactionCategory.food),
        _tx(date: DateTime(2026, 9, 15), amount: 80, category: TransactionCategory.transport),
        _tx(date: DateTime(2026, 9, 13), amount: 300, category: TransactionCategory.food),
        _tx(date: DateTime(2026, 9, 16), amount: 50, type: TransactionType.income, category: TransactionCategory.refund),
      ];
      expect(FinancialCalculator.foodSpendInRange(txs, range), 120);
    });

    test('periodSummary exposes net, category maps and the top category', () {
      final range = FinancialCalculator.monthRange(now);
      final txs = [
        _tx(date: DateTime(2026, 9, 2), amount: 300, category: TransactionCategory.food),
        _tx(date: DateTime(2026, 9, 3), amount: 100, category: TransactionCategory.transport),
        _tx(date: DateTime(2026, 9, 4), amount: 1000, type: TransactionType.income, category: TransactionCategory.parents),
      ];
      final summary = FinancialCalculator.periodSummary(txs, range);
      expect(summary.net, 600);
      expect(summary.topExpenseCategory?.key, TransactionCategory.food);
      expect(summary.incomeByCategory[TransactionCategory.parents], 1000);
      expect(summary.isEmpty, isFalse);
      expect(FinancialCalculator.periodSummary(const [], range).topExpenseCategory, isNull);
    });
  });

  group('FinancialInsightService', () {
    FinancialInsight? byTitle(List<FinancialInsight> list, String prefix) {
      for (final i in list) {
        if (i.title.startsWith(prefix)) return i;
      }
      return null;
    }

    test('empty transactions produce a single onboarding insight', () {
      final insights = FinancialInsightService.generateInsights(
        transactions: const [],
        monthlyBudget: 5000,
        totalIncome: 0,
        totalExpense: 0,
        now: now,
      );
      expect(insights.length, 1);
      expect(insights.single.title, 'Start tracking');
      expect(insights.single.tone, InsightTone.info);
    });

    test('savings tiers: strong, modest and negative', () {
      final txs = [_tx(date: now, amount: 100)];
      final strong = FinancialInsightService.generateInsights(
        transactions: txs,
        monthlyBudget: null,
        totalIncome: 1000,
        totalExpense: 700,
        now: now,
      );
      expect(byTitle(strong, 'Strong savings rate')?.tone, InsightTone.positive);

      final modest = FinancialInsightService.generateInsights(
        transactions: txs,
        monthlyBudget: null,
        totalIncome: 1000,
        totalExpense: 900,
        now: now,
      );
      expect(byTitle(modest, 'Modest savings')?.tone, InsightTone.info);

      final negative = FinancialInsightService.generateInsights(
        transactions: txs,
        monthlyBudget: null,
        totalIncome: 1000,
        totalExpense: 1200,
        now: now,
      );
      expect(byTitle(negative, 'Spending exceeds income')?.tone, InsightTone.warning);
    });

    test('expenses without income are flagged as informational', () {
      final insights = FinancialInsightService.generateInsights(
        transactions: [_tx(date: now, amount: 100)],
        monthlyBudget: null,
        totalIncome: 0,
        totalExpense: 100,
        now: now,
      );
      expect(byTitle(insights, 'No income recorded')?.tone, InsightTone.info);
    });

    test('top category is reported and warns when it dominates', () {
      final insights = FinancialInsightService.generateInsights(
        transactions: [
          _tx(date: now, amount: 800, category: TransactionCategory.food),
          _tx(date: now, amount: 200, category: TransactionCategory.transport),
        ],
        monthlyBudget: null,
        totalIncome: 0,
        totalExpense: 1000,
        now: now,
      );
      final top = byTitle(insights, 'Top spend: Food');
      expect(top, isNotNull);
      expect(top!.tone, InsightTone.warning);
      expect(top.message, contains('80%'));
    });

    test('budget benchmark: over budget, alert and on track', () {
      List<FinancialInsight> run(double spent, double budget) => FinancialInsightService.generateInsights(
            transactions: [_tx(date: DateTime(2026, 9, 5), amount: spent)],
            monthlyBudget: budget,
            totalIncome: 0,
            totalExpense: spent,
            now: now,
          );
      expect(byTitle(run(6000, 5000), 'Over budget')?.tone, InsightTone.warning);
      expect(byTitle(run(4200, 5000), 'Budget alert')?.tone, InsightTone.warning);
      expect(byTitle(run(1000, 5000), 'Budget on track')?.tone, InsightTone.positive);
      expect(byTitle(run(1000, 0), 'Budget'), isNull);
    });

    test('meal budget: exceeded and within', () {
      List<FinancialInsight> run(double food, double weekly) => FinancialInsightService.generateInsights(
            transactions: [
              _tx(date: DateTime(2026, 9, 15), amount: food, category: TransactionCategory.food),
            ],
            monthlyBudget: null,
            totalIncome: 0,
            totalExpense: food,
            weeklyMealBudget: weekly,
            now: now,
          );
      expect(byTitle(run(1500, 1000), 'Meal budget exceeded')?.tone, InsightTone.warning);
      expect(byTitle(run(400, 1000), 'Meals within budget')?.tone, InsightTone.positive);
      expect(byTitle(run(400, 0), 'Meal'), isNull);
    });
  });
}
