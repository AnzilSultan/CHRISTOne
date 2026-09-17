import 'package:christone/config/theme/app_colors.dart';
import 'package:christone/config/theme/theme_extensions.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/shared/widgets/charts/budget_usage_bar.dart';
import 'package:christone/shared/widgets/charts/category_donut_chart.dart';
import 'package:christone/shared/widgets/charts/chart_utils.dart';
import 'package:christone/shared/widgets/charts/income_vs_expense_bar_chart.dart';
import 'package:christone/shared/widgets/charts/spending_trend_chart.dart';
import 'package:christone/shared/widgets/charts/weekly_spending_bar_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {bool dark = false}) {
  return MaterialApp(
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: dark ? AppColors.darkColorScheme : AppColors.lightColorScheme,
      extensions: [dark ? ChristOneColors.dark() : ChristOneColors.light()],
    ),
    home: Scaffold(
      body: SingleChildScrollView(
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

Future<void> _pumpAt360(WidgetTester tester, Widget child, {bool dark = false}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host(child, dark: dark));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

final DateTime _monday = DateTime(2026, 9, 14);

List<DailySpend> _days(List<double> amounts) => [
      for (var i = 0; i < amounts.length; i++) DailySpend(_monday.add(Duration(days: i)), amounts[i]),
    ];

List<WeeklySpend> _weeks(List<double> amounts) => [
      for (var i = 0; i < amounts.length; i++) WeeklySpend(_monday.add(Duration(days: 7 * i)), amounts[i]),
    ];

List<MonthlyTotals> _months(List<(double, double)> pairs) => [
      for (var i = 0; i < pairs.length; i++) MonthlyTotals(DateTime(2026, 4 + i, 1), pairs[i].$1, pairs[i].$2),
    ];

void main() {
  group('chart utils', () {
    test('niceCeiling rounds up to 1/2/2.5/5/10 multiples and guards bad input', () {
      expect(niceCeiling(0), 100);
      expect(niceCeiling(-5), 100);
      expect(niceCeiling(double.nan), 100);
      expect(niceCeiling(double.infinity), 100);
      expect(niceCeiling(7), 10);
      expect(niceCeiling(10), 10);
      expect(niceCeiling(11), 20);
      expect(niceCeiling(230), 250);
      expect(niceCeiling(260), 500);
      expect(niceCeiling(1800), 2000);
      expect(niceCeiling(123456789), 200000000);
    });

    test('axisMax adds headroom above the largest finite value', () {
      expect(axisMax(const []), 100);
      expect(axisMax(const [0, 0]), 100);
      expect(axisMax(const [900]), 1000);
      expect(axisMax(const [double.nan, 4500]), 5000);
      expect(axisMax(const [95]), 200);
    });

    test('allZero', () {
      expect(allZero(const []), isTrue);
      expect(allZero(const [0, 0]), isTrue);
      expect(allZero(const [0, 0.5]), isFalse);
    });
  });

  group('CategoryDonutChart', () {
    testWidgets('empty map shows the placeholder', (tester) async {
      await _pumpAt360(tester, const CategoryDonutChart(data: {}));
      expect(find.byType(ChartPlaceholder), findsOneWidget);
    });

    testWidgets('all-zero map shows the placeholder', (tester) async {
      await _pumpAt360(
        tester,
        const CategoryDonutChart(data: {TransactionCategory.food: 0, TransactionCategory.transport: 0}),
      );
      expect(find.byType(ChartPlaceholder), findsOneWidget);
    });

    testWidgets('single category renders a legend with amount and 100%', (tester) async {
      await _pumpAt360(tester, const CategoryDonutChart(data: {TransactionCategory.food: 1234}));
      expect(find.byType(ChartPlaceholder), findsNothing);
      expect(find.text('Food'), findsOneWidget);
      expect(find.text('₹1,234'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('many categories with large values render without overflow in dark mode', (tester) async {
      final data = <TransactionCategory, double>{
        for (final c in TransactionCategory.expenseCategories) c: 12345678.0 * (c.paletteIndex + 1),
      };
      await _pumpAt360(tester, CategoryDonutChart(data: data), dark: true);
      expect(find.text('Others'), findsOneWidget);
      expect(find.byType(ChartPlaceholder), findsNothing);
    });
  });

  group('SpendingTrendChart', () {
    testWidgets('empty list shows the placeholder', (tester) async {
      await _pumpAt360(tester, const SpendingTrendChart(data: []));
      expect(find.byType(ChartPlaceholder), findsOneWidget);
    });

    testWidgets('all-zero week shows the placeholder', (tester) async {
      await _pumpAt360(tester, SpendingTrendChart(data: _days([0, 0, 0, 0, 0, 0, 0])));
      expect(find.byType(ChartPlaceholder), findsOneWidget);
    });

    testWidgets('single point renders with its weekday label', (tester) async {
      await _pumpAt360(tester, SpendingTrendChart(data: _days([250])));
      expect(find.byType(ChartPlaceholder), findsNothing);
      expect(find.text('Mon'), findsOneWidget);
    });

    testWidgets('seven points with large values render weekday labels in both themes', (tester) async {
      final data = _days([0, 150000, 3000, 0, 999999, 12, 45000]);
      await _pumpAt360(tester, SpendingTrendChart(data: data));
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Sun'), findsOneWidget);
      await _pumpAt360(tester, SpendingTrendChart(data: data), dark: true);
      expect(find.text('Wed'), findsOneWidget);
    });
  });

  group('WeeklySpendingBarChart', () {
    testWidgets('empty and all-zero show the placeholder', (tester) async {
      await _pumpAt360(tester, const WeeklySpendingBarChart(data: []));
      expect(find.byType(ChartPlaceholder), findsOneWidget);
      await _pumpAt360(tester, WeeklySpendingBarChart(data: _weeks([0, 0, 0])));
      expect(find.byType(ChartPlaceholder), findsOneWidget);
    });

    testWidgets('single week renders its label', (tester) async {
      await _pumpAt360(tester, WeeklySpendingBarChart(data: _weeks([820])));
      expect(find.byType(ChartPlaceholder), findsNothing);
      expect(find.text('14 Sep'), findsOneWidget);
    });

    testWidgets('eight weeks render with the latest week labelled', (tester) async {
      await _pumpAt360(tester, WeeklySpendingBarChart(data: _weeks([100, 0, 2500, 400, 0, 78000, 300, 950])));
      expect(find.text('2 Nov'), findsOneWidget);
      await _pumpAt360(
        tester,
        WeeklySpendingBarChart(data: _weeks([100, 0, 2500, 400, 0, 78000, 300, 950])),
        dark: true,
      );
      expect(find.byType(ChartPlaceholder), findsNothing);
    });
  });

  group('IncomeVsExpenseBarChart', () {
    testWidgets('empty and all-zero show the placeholder', (tester) async {
      await _pumpAt360(tester, const IncomeVsExpenseBarChart(data: []));
      expect(find.byType(ChartPlaceholder), findsOneWidget);
      await _pumpAt360(tester, IncomeVsExpenseBarChart(data: _months([(0, 0), (0, 0)])));
      expect(find.byType(ChartPlaceholder), findsOneWidget);
    });

    testWidgets('single month renders legend and label', (tester) async {
      await _pumpAt360(tester, IncomeVsExpenseBarChart(data: _months([(5000, 3200)])));
      expect(find.text('Income'), findsOneWidget);
      expect(find.text('Expense'), findsOneWidget);
      expect(find.text('Apr'), findsOneWidget);
    });

    testWidgets('six months with large values render every month label', (tester) async {
      final data = _months([(0, 500), (150000, 90000), (0, 0), (2500000, 1000), (12, 0), (8000, 8000)]);
      await _pumpAt360(tester, IncomeVsExpenseBarChart(data: data));
      for (final label in ['Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep']) {
        expect(find.text(label), findsOneWidget);
      }
      await _pumpAt360(tester, IncomeVsExpenseBarChart(data: data), dark: true);
      expect(find.byType(ChartPlaceholder), findsNothing);
    });
  });

  group('BudgetUsageBar', () {
    testWidgets('no budget shows an explicit label', (tester) async {
      await _pumpAt360(tester, const BudgetUsageBar(spent: 100, budget: 0));
      expect(find.text('No budget set'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('shows percentage and amounts and clamps the fill past 100%', (tester) async {
      await _pumpAt360(tester, const BudgetUsageBar(spent: 2500, budget: 5000));
      expect(find.text('50% used'), findsOneWidget);
      expect(find.text('₹2,500 of ₹5,000'), findsOneWidget);
      var bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
      expect(bar.value, 0.5);
      expect(bar.color, AppColors.success);

      await _pumpAt360(tester, const BudgetUsageBar(spent: 4200, budget: 5000));
      expect(find.text('84% used'), findsOneWidget);
      bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
      expect(bar.color, AppColors.warning);

      await _pumpAt360(tester, const BudgetUsageBar(spent: 7500, budget: 5000));
      expect(find.text('150% used'), findsOneWidget);
      bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
      expect(bar.value, 1.0);
      expect(bar.color, AppColors.expense);
    });

    testWidgets('uses the dark semantic colours in dark mode', (tester) async {
      await _pumpAt360(tester, const BudgetUsageBar(spent: 7500, budget: 5000), dark: true);
      final bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
      expect(bar.color, AppColors.expenseDark);
    });
  });
}
