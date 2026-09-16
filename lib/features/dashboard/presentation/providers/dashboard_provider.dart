import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/providers/firebase_providers.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:christone/features/dashboard/domain/entities/savings_goal.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/domain/repositories/dashboard_repository_interface.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/features/dashboard/domain/services/financial_insight_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dashboardRepositoryProvider = Provider<IDashboardRepository>((ref) {
  return DashboardRepository(ref.watch(firestoreProvider));
});

// ───────────────────────── Source streams ─────────────────────────

/// Every transaction for the signed-in user, newest first, live.
final transactionsProvider = StreamProvider<List<Transaction>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const <Transaction>[]);
  return ref.watch(dashboardRepositoryProvider).watchTransactions(uid);
});

final savingsGoalsProvider = StreamProvider<List<SavingsGoal>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const <SavingsGoal>[]);
  return ref.watch(dashboardRepositoryProvider).watchSavingsGoals(uid);
});

// ───────────────────────── Budget (from the profile) ─────────────────────────

/// The student's monthly budget from users/{uid}.monthlyBudget; null until set.
final monthlyBudgetProvider = Provider<double?>((ref) {
  return ref.watch(authProvider.select((s) => s.user?.monthlyBudget));
});

/// Weekly meal budget from users/{uid}.weeklyMealBudget; null until set.
final weeklyMealBudgetProvider = Provider<double?>((ref) {
  return ref.watch(authProvider.select((s) => s.user?.weeklyMealBudget));
});

// ───────────────────────── Month-to-date (Home, alerts, meals) ─────────────────────────

/// Calendar-month figures independent of the dashboard period filter.
final monthSummaryProvider = Provider<AsyncValue<MonthSummary>>((ref) {
  final budget = ref.watch(monthlyBudgetProvider);
  return ref.watch(transactionsProvider).whenData(
        (txs) => FinancialCalculator.monthSummary(
          txs,
          monthlyBudget: budget,
          now: DateTime.now(),
        ),
      );
});

final recentTransactionsProvider = Provider<AsyncValue<List<Transaction>>>((ref) {
  return ref.watch(transactionsProvider).whenData(
        (txs) => txs.take(AppConstants.recentTransactionsLimit).toList(growable: false),
      );
});

/// Food-category spend for the current Monday-to-Sunday week (actual meal
/// spending for planned-vs-actual comparisons).
final currentWeekFoodSpendProvider = Provider<AsyncValue<double>>((ref) {
  return ref.watch(transactionsProvider).whenData(
        (txs) => FinancialCalculator.foodSpendInRange(
          txs,
          FinancialCalculator.weekRange(DateTime.now()),
        ),
      );
});

// ───────────────────────── Dashboard period views ─────────────────────────

final dashboardPeriodProvider = StateProvider<DashboardPeriod>((ref) => DashboardPeriod.thisMonth);

final periodSummaryProvider = Provider<AsyncValue<PeriodSummary>>((ref) {
  final period = ref.watch(dashboardPeriodProvider);
  return ref.watch(transactionsProvider).whenData(
        (txs) => FinancialCalculator.periodSummary(
          txs,
          FinancialCalculator.rangeFor(period, DateTime.now()),
        ),
      );
});

final periodTransactionsProvider = Provider<AsyncValue<List<Transaction>>>((ref) {
  final period = ref.watch(dashboardPeriodProvider);
  return ref.watch(transactionsProvider).whenData(
        (txs) => FinancialCalculator.inRange(
          txs,
          FinancialCalculator.rangeFor(period, DateTime.now()),
        ),
      );
});

/// Last 7 days of expenses, oldest first.
final dailySpendingProvider = Provider<AsyncValue<List<DailySpend>>>((ref) {
  return ref.watch(transactionsProvider).whenData(
        (txs) => FinancialCalculator.dailySpending(txs, DateTime.now()),
      );
});

/// Last 8 weeks of expenses, oldest first.
final weeklySpendingProvider = Provider<AsyncValue<List<WeeklySpend>>>((ref) {
  return ref.watch(transactionsProvider).whenData(
        (txs) => FinancialCalculator.weeklySpending(txs, DateTime.now()),
      );
});

/// Last 6 months of income vs expense, oldest first.
final monthlyTotalsProvider = Provider<AsyncValue<List<MonthlyTotals>>>((ref) {
  return ref.watch(transactionsProvider).whenData(
        (txs) => FinancialCalculator.monthlyTotals(txs, DateTime.now()),
      );
});

final semesterSummaryProvider = Provider<AsyncValue<SemesterSummary>>((ref) {
  return ref.watch(transactionsProvider).whenData(
        (txs) => FinancialCalculator.semesterSummary(txs, DateTime.now()),
      );
});

final financialInsightsProvider = Provider<AsyncValue<List<FinancialInsight>>>((ref) {
  final monthlyBudget = ref.watch(monthlyBudgetProvider);
  final weeklyMealBudget = ref.watch(weeklyMealBudgetProvider);
  final period = ref.watch(dashboardPeriodProvider);
  return ref.watch(transactionsProvider).whenData((txs) {
    final now = DateTime.now();
    final summary = FinancialCalculator.periodSummary(
      txs,
      FinancialCalculator.rangeFor(period, now),
    );
    return FinancialInsightService.generateInsights(
      transactions: FinancialCalculator.inRange(txs, summary.range),
      monthlyBudget: monthlyBudget,
      totalIncome: summary.income,
      totalExpense: summary.expense,
      weeklyMealBudget: weeklyMealBudget,
      now: now,
    );
  });
});

// ───────────────────────── Transactions screen filters ─────────────────────────

final transactionTypeFilterProvider = StateProvider<TransactionType?>((ref) => null);
