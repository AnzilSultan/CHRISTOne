import 'package:christone/config/theme/app_theme.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/dashboard/domain/entities/savings_goal.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Regression coverage for the "dashboard goes blank right after the first
/// transaction" bug: PeriodSummaryTiles rendered a stretch-aligned Row
/// directly inside the dashboard's ListView, which has no bounded height for
/// the Row to stretch to. Flutter throws "BoxConstraints forces an infinite
/// height" during layout, and that layout failure blanks the whole sliver
/// list. The fix wraps the Row in an IntrinsicHeight. This test pumps
/// DashboardScreen with at least one transaction present — the exact
/// condition that switches the screen from its (unaffected) empty state to
/// the body that renders PeriodSummaryTiles — and fails if any exception is
/// thrown during layout, or if the summary figures do not end up on screen.
List<Override> _overridesWithTransactions(List<Transaction> transactions) {
  return [
    currentUidProvider.overrideWithValue('u1'),
    monthlyBudgetProvider.overrideWithValue(10000.0),
    weeklyMealBudgetProvider.overrideWithValue(500.0),
    transactionsProvider.overrideWith((ref) => Stream.value(transactions)),
    savingsGoalsProvider.overrideWith((ref) => Stream.value(const <SavingsGoal>[])),
  ];
}

Widget _host(List<Override> overrides) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: AppTheme.light(),
      home: const DashboardScreen(),
    ),
  );
}

void main() {
  group('DashboardScreen', () {
    testWidgets('renders the summary tiles without a layout exception once a '
        'transaction exists', (tester) async {
      final now = DateTime.now();
      final transactions = [
        Transaction(
          id: 't1',
          userId: 'u1',
          type: TransactionType.income,
          amount: 2000,
          category: TransactionCategory.allowance,
          title: 'Monthly allowance',
          date: now,
        ),
        Transaction(
          id: 't2',
          userId: 'u1',
          type: TransactionType.expense,
          amount: 500,
          category: TransactionCategory.food,
          title: 'Canteen lunch',
          date: now,
        ),
      ];

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_host(_overridesWithTransactions(transactions)));
      await tester.pumpAndSettle();

      // The exact assertion that would have caught the bug: no exception was
      // thrown while laying out the dashboard body.
      expect(tester.takeException(), isNull);

      // And the figures the crash used to hide are actually on screen.
      expect(find.text('₹2,000'), findsOneWidget);
      expect(find.text('₹500'), findsWidgets);
      expect(find.text('₹1,500'), findsOneWidget);
    });

    testWidgets('stays exception-free across consecutive transaction updates',
        (tester) async {
      final now = DateTime.now();
      final one = [
        Transaction(
          id: 't1',
          userId: 'u1',
          type: TransactionType.income,
          amount: 2000,
          category: TransactionCategory.allowance,
          title: 'Monthly allowance',
          date: now,
        ),
      ];
      final two = [
        ...one,
        Transaction(
          id: 't2',
          userId: 'u1',
          type: TransactionType.expense,
          amount: 500,
          category: TransactionCategory.food,
          title: 'Canteen lunch',
          date: now,
        ),
      ];
      final three = [
        ...two,
        Transaction(
          id: 't3',
          userId: 'u1',
          type: TransactionType.expense,
          amount: 100,
          category: TransactionCategory.transport,
          title: 'Bus pass',
          date: now,
        ),
      ];

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Empty first (the pre-transaction state), like a real session.
      await tester.pumpWidget(_host(_overridesWithTransactions(const [])));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (final snapshot in [one, two, three]) {
        await tester.pumpWidget(_host(_overridesWithTransactions(snapshot)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
