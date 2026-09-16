import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/presentation/providers/firebase_providers.dart';
import '../../domain/repositories/dashboard_repository_interface.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../domain/entities/savings_goal.dart';
import '../../domain/services/financial_insight_service.dart';

final dashboardRepositoryProvider = Provider<IDashboardRepository>((ref) {
  return DashboardRepository(ref.watch(firestoreProvider));
});

final transactionTypeFilterProvider = StateProvider<TransactionType?>((ref) => null);

final savingsGoalsProvider = StreamProvider.family<List<SavingsGoal>, String>((ref, userId) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return repository.watchSavingsGoals(userId);
});

final selectedPeriodProvider = StateProvider<String>((ref) => 'This Month');

final filteredTransactionsProvider = Provider<AsyncValue<List<Transaction>>>((ref) {
  final transactionsAsync = ref.watch(recentTransactionsProvider);
  final period = ref.watch(selectedPeriodProvider);

  return transactionsAsync.whenData((transactions) {
    final now = DateTime.now();
    DateTime startDate;

    switch (period) {
      case 'This Week':
        // Start of current week (Monday)
        startDate = DateTime(now.year, now.month, now.day - (now.weekday - 1));
        break;
      case 'This Month':
        // Start of current month
        startDate = DateTime(now.year, now.month, 1);
        break;
      case 'Last 30 Days':
        startDate = now.subtract(const Duration(days: 30));
        break;
      case 'This Semester':
        // Academic Semester: Monsoon (July 1 - Dec 31) or Spring (Jan 1 - June 30)
        startDate = now.month >= 7 ? DateTime(now.year, 7, 1) : DateTime(now.year, 1, 1);
        break;
      default:
        startDate = DateTime(now.year, now.month, 1);
    }

    return transactions
        .where((t) => t.date.isAfter(startDate) || t.date.isAtSameMomentAs(startDate))
        .toList();
  });
});

final totalIncomeProvider = Provider<AsyncValue<double>>((ref) {
  return ref.watch(filteredTransactionsProvider).whenData((transactions) {
    return transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (acc, item) => acc + item.amount);
  });
});

final totalExpenseProvider = Provider<AsyncValue<double>>((ref) {
  return ref.watch(filteredTransactionsProvider).whenData((transactions) {
    return transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (acc, item) => acc + item.amount);
  });
});

final dailySpendingProvider = Provider<AsyncValue<List<MapEntry<int, double>>>>((ref) {
  return ref.watch(recentTransactionsProvider).whenData((transactions) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Group last 7 days of expenses
    final Map<int, double> daily = {};
    for (int i = 0; i < 7; i++) {
      daily[i] = 0.0;
    }
    
    for (final t in transactions) {
      if (t.type == TransactionType.expense) {
        final txDate = DateTime(t.date.year, t.date.month, t.date.day);
        final diff = today.difference(txDate).inDays;
        if (diff >= 0 && diff < 7) {
          // Store it from oldest to newest: 0 is 6 days ago, 6 is today
          final index = 6 - diff;
          daily[index] = (daily[index] ?? 0.0) + t.amount;
        }
      }
    }
    
    return daily.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
  });
});

final netBalanceProvider = Provider<AsyncValue<double>>((ref) {
  final incomeAsync = ref.watch(totalIncomeProvider);
  final expenseAsync = ref.watch(totalExpenseProvider);
  
  if (incomeAsync is AsyncData && expenseAsync is AsyncData) {
    return AsyncData((incomeAsync.value ?? 0) - (expenseAsync.value ?? 0));
  } else if (incomeAsync is AsyncError) {
    return AsyncError(incomeAsync.error ?? 'Unknown error', incomeAsync.stackTrace ?? StackTrace.current);
  } else if (expenseAsync is AsyncError) {
    return AsyncError(expenseAsync.error ?? 'Unknown error', expenseAsync.stackTrace ?? StackTrace.current);
  }
  return const AsyncLoading();
});

final spendingByCategoryProvider = Provider<AsyncValue<Map<String, double>>>((ref) {
  return ref.watch(filteredTransactionsProvider).whenData((transactions) {
    final Map<String, double> categorySums = {};
    for (final t in transactions) {
      if (t.type == TransactionType.expense) {
        categorySums[t.category.displayName] = (categorySums[t.category.displayName] ?? 0) + t.amount;
      }
    }
    return categorySums;
  });
});

final semesterSummaryProvider = Provider<AsyncValue<({double totalIncome, double totalExpense, double savings, String semesterName})>>((ref) {
  final transactionsAsync = ref.watch(recentTransactionsProvider);
  return transactionsAsync.whenData((transactions) {
    final now = DateTime.now();
    final isMonsoon = now.month >= 7;
    final startDate = isMonsoon ? DateTime(now.year, 7, 1) : DateTime(now.year, 1, 1);
    final semesterName = isMonsoon ? 'Monsoon Semester ${now.year}' : 'Spring Semester ${now.year}';

    final semTxns = transactions
        .where((t) => t.date.isAfter(startDate) || t.date.isAtSameMomentAs(startDate))
        .toList();

    final income = semTxns
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    final expense = semTxns
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    return (
      totalIncome: income,
      totalExpense: expense,
      savings: income - expense,
      semesterName: semesterName,
    );
  });
});

final financialInsightsProvider = Provider<AsyncValue<List<FinancialInsight>>>((ref) {
  final transactionsAsync = ref.watch(filteredTransactionsProvider);
  final budgetAsync = ref.watch(currentBudgetProvider);
  final incomeAsync = ref.watch(totalIncomeProvider);
  final expenseAsync = ref.watch(totalExpenseProvider);

  if (transactionsAsync is AsyncData &&
      budgetAsync is AsyncData &&
      incomeAsync is AsyncData &&
      expenseAsync is AsyncData) {
    final insights = FinancialInsightService.generateInsights(
      transactions: transactionsAsync.value ?? [],
      budget: budgetAsync.value,
      totalIncome: incomeAsync.value ?? 0.0,
      totalExpense: expenseAsync.value ?? 0.0,
    );
    return AsyncData(insights);
  }

  return const AsyncData([]);
});
