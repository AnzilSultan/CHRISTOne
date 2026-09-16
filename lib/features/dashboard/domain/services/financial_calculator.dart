import 'package:christone/features/dashboard/domain/entities/transaction.dart';

/// Half-open date range: [start, end).
class DateRange {
  final DateTime start;
  final DateTime end;

  const DateRange(this.start, this.end);

  bool contains(DateTime date) => !date.isBefore(start) && date.isBefore(end);

  @override
  String toString() => 'DateRange($start → $end)';
}

enum DashboardPeriod {
  thisWeek('This Week'),
  thisMonth('This Month'),
  last30Days('Last 30 Days'),
  thisSemester('This Semester');

  const DashboardPeriod(this.label);
  final String label;
}

class MonthSummary {
  final DateRange range;
  final double income;
  final double expense;
  final double foodExpense;
  final double? monthlyBudget;
  final int transactionCount;

  const MonthSummary({
    required this.range,
    required this.income,
    required this.expense,
    required this.foodExpense,
    required this.monthlyBudget,
    required this.transactionCount,
  });

  double get savings => income - expense;
  bool get hasBudget => (monthlyBudget ?? 0) > 0;
  double? get remainingBudget => hasBudget ? monthlyBudget! - expense : null;

  /// Fraction of the budget used (can exceed 1.0 when over budget).
  double? get budgetUsage => hasBudget ? expense / monthlyBudget! : null;
  bool get isOverBudget => hasBudget && expense > monthlyBudget!;
  bool get isEmpty => transactionCount == 0;
}

class PeriodSummary {
  final DateRange range;
  final double income;
  final double expense;
  final Map<TransactionCategory, double> expenseByCategory;
  final Map<TransactionCategory, double> incomeByCategory;
  final int transactionCount;

  const PeriodSummary({
    required this.range,
    required this.income,
    required this.expense,
    required this.expenseByCategory,
    required this.incomeByCategory,
    required this.transactionCount,
  });

  double get net => income - expense;
  bool get isEmpty => transactionCount == 0;

  /// Largest expense category, or null when there are no expenses.
  MapEntry<TransactionCategory, double>? get topExpenseCategory {
    if (expenseByCategory.isEmpty) return null;
    return expenseByCategory.entries.reduce((a, b) => a.value >= b.value ? a : b);
  }
}

class DailySpend {
  final DateTime day;
  final double amount;

  const DailySpend(this.day, this.amount);
}

class WeeklySpend {
  final DateTime weekStart;
  final double amount;

  const WeeklySpend(this.weekStart, this.amount);
}

class MonthlyTotals {
  final DateTime month;
  final double income;
  final double expense;

  const MonthlyTotals(this.month, this.income, this.expense);

  double get net => income - expense;
}

class SemesterSummary {
  final String name;
  final DateRange range;
  final double income;
  final double expense;
  final int transactionCount;

  const SemesterSummary({
    required this.name,
    required this.range,
    required this.income,
    required this.expense,
    required this.transactionCount,
  });

  double get savings => income - expense;
}

/// Pure, deterministic financial math over transaction lists. Every number on
/// Home, Dashboard and Analytics is produced here from real records.
abstract final class FinancialCalculator {
  static DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Monday 00:00 of the week containing [d].
  static DateTime startOfWeek(DateTime d) {
    final day = startOfDay(d);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  static DateTime startOfMonth(DateTime d) => DateTime(d.year, d.month, 1);

  static DateTime startOfNextMonth(DateTime d) =>
      d.month == 12 ? DateTime(d.year + 1, 1, 1) : DateTime(d.year, d.month + 1, 1);

  static DateRange dayRange(DateTime d) =>
      DateRange(startOfDay(d), startOfDay(d).add(const Duration(days: 1)));

  static DateRange weekRange(DateTime d) =>
      DateRange(startOfWeek(d), startOfWeek(d).add(const Duration(days: 7)));

  static DateRange monthRange(DateTime d) => DateRange(startOfMonth(d), startOfNextMonth(d));

  /// Academic calendar used by CHRIST University: Monsoon semester (July to
  /// December) and Spring semester (January to June).
  static DateRange semesterRange(DateTime d) {
    if (d.month >= 7) return DateRange(DateTime(d.year, 7, 1), DateTime(d.year + 1, 1, 1));
    return DateRange(DateTime(d.year, 1, 1), DateTime(d.year, 7, 1));
  }

  static String semesterName(DateTime d) =>
      d.month >= 7 ? 'Monsoon Semester ${d.year}' : 'Spring Semester ${d.year}';

  static DateRange rangeFor(DashboardPeriod period, DateTime now) {
    switch (period) {
      case DashboardPeriod.thisWeek:
        return weekRange(now);
      case DashboardPeriod.thisMonth:
        return monthRange(now);
      case DashboardPeriod.last30Days:
        final end = startOfDay(now).add(const Duration(days: 1));
        return DateRange(end.subtract(const Duration(days: 30)), end);
      case DashboardPeriod.thisSemester:
        return semesterRange(now);
    }
  }

  static List<Transaction> inRange(Iterable<Transaction> txs, DateRange range) =>
      txs.where((t) => range.contains(t.date)).toList(growable: false);

  static double sumOf(Iterable<Transaction> txs, TransactionType type) =>
      txs.where((t) => t.type == type).fold(0.0, (sum, t) => sum + t.amount);

  static double sumOfCategory(Iterable<Transaction> txs, TransactionCategory category) =>
      txs.where((t) => t.category == category).fold(0.0, (sum, t) => sum + t.amount);

  static Map<TransactionCategory, double> byCategory(
    Iterable<Transaction> txs,
    TransactionType type,
  ) {
    final map = <TransactionCategory, double>{};
    for (final t in txs) {
      if (t.type != type) continue;
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    final sorted = map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return {for (final e in sorted) e.key: e.value};
  }

  static MonthSummary monthSummary(
    Iterable<Transaction> txs, {
    required double? monthlyBudget,
    required DateTime now,
  }) {
    final range = monthRange(now);
    final monthTxs = inRange(txs, range);
    return MonthSummary(
      range: range,
      income: sumOf(monthTxs, TransactionType.income),
      expense: sumOf(monthTxs, TransactionType.expense),
      foodExpense: monthTxs
          .where((t) => t.isExpense && t.category == TransactionCategory.food)
          .fold(0.0, (sum, t) => sum + t.amount),
      monthlyBudget: (monthlyBudget ?? 0) > 0 ? monthlyBudget : null,
      transactionCount: monthTxs.length,
    );
  }

  static PeriodSummary periodSummary(Iterable<Transaction> txs, DateRange range) {
    final periodTxs = inRange(txs, range);
    return PeriodSummary(
      range: range,
      income: sumOf(periodTxs, TransactionType.income),
      expense: sumOf(periodTxs, TransactionType.expense),
      expenseByCategory: byCategory(periodTxs, TransactionType.expense),
      incomeByCategory: byCategory(periodTxs, TransactionType.income),
      transactionCount: periodTxs.length,
    );
  }

  /// Expense totals per day for the last [days] days, oldest first.
  static List<DailySpend> dailySpending(
    Iterable<Transaction> txs,
    DateTime now, {
    int days = 7,
  }) {
    final today = startOfDay(now);
    final buckets = <DateTime, double>{
      for (var i = days - 1; i >= 0; i--) today.subtract(Duration(days: i)): 0.0,
    };
    for (final t in txs) {
      if (!t.isExpense) continue;
      final day = startOfDay(t.date);
      if (buckets.containsKey(day)) buckets[day] = buckets[day]! + t.amount;
    }
    return buckets.entries.map((e) => DailySpend(e.key, e.value)).toList(growable: false);
  }

  /// Expense totals per ISO week for the last [weeks] weeks, oldest first.
  static List<WeeklySpend> weeklySpending(
    Iterable<Transaction> txs,
    DateTime now, {
    int weeks = 8,
  }) {
    final thisWeek = startOfWeek(now);
    final buckets = <DateTime, double>{
      for (var i = weeks - 1; i >= 0; i--) thisWeek.subtract(Duration(days: 7 * i)): 0.0,
    };
    for (final t in txs) {
      if (!t.isExpense) continue;
      final week = startOfWeek(t.date);
      if (buckets.containsKey(week)) buckets[week] = buckets[week]! + t.amount;
    }
    return buckets.entries.map((e) => WeeklySpend(e.key, e.value)).toList(growable: false);
  }

  /// Income and expense totals per calendar month for the last [months]
  /// months (including the current one), oldest first.
  static List<MonthlyTotals> monthlyTotals(
    Iterable<Transaction> txs,
    DateTime now, {
    int months = 6,
  }) {
    final result = <MonthlyTotals>[];
    for (var i = months - 1; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final range = monthRange(month);
      final monthTxs = inRange(txs, range);
      result.add(MonthlyTotals(
        month,
        sumOf(monthTxs, TransactionType.income),
        sumOf(monthTxs, TransactionType.expense),
      ));
    }
    return result;
  }

  static SemesterSummary semesterSummary(Iterable<Transaction> txs, DateTime now) {
    final range = semesterRange(now);
    final semTxs = inRange(txs, range);
    return SemesterSummary(
      name: semesterName(now),
      range: range,
      income: sumOf(semTxs, TransactionType.income),
      expense: sumOf(semTxs, TransactionType.expense),
      transactionCount: semTxs.length,
    );
  }

  /// Food-category expenses within [range] (used for planned vs actual meal
  /// spending).
  static double foodSpendInRange(Iterable<Transaction> txs, DateRange range) =>
      inRange(txs, range)
          .where((t) => t.isExpense && t.category == TransactionCategory.food)
          .fold(0.0, (sum, t) => sum + t.amount);
}
