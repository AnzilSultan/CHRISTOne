import 'package:christone/features/notifications/domain/services/budget_alert_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BudgetAlertService.thresholdCrossed', () {
    test('returns null when no budget is set', () {
      expect(BudgetAlertService.thresholdCrossed(monthToDateExpense: 5000, monthlyBudget: null), isNull);
      expect(BudgetAlertService.thresholdCrossed(monthToDateExpense: 5000, monthlyBudget: 0), isNull);
    });

    test('returns null below 80% usage', () {
      expect(BudgetAlertService.thresholdCrossed(monthToDateExpense: 7999, monthlyBudget: 10000), isNull);
      expect(BudgetAlertService.thresholdCrossed(monthToDateExpense: 0, monthlyBudget: 10000), isNull);
    });

    test('returns the warning threshold between 80% and 100%', () {
      expect(BudgetAlertService.thresholdCrossed(monthToDateExpense: 8000, monthlyBudget: 10000), 0.8);
      expect(BudgetAlertService.thresholdCrossed(monthToDateExpense: 9999, monthlyBudget: 10000), 0.8);
    });

    test('returns the exceeded threshold at or above 100%', () {
      expect(BudgetAlertService.thresholdCrossed(monthToDateExpense: 10000, monthlyBudget: 10000), 1.0);
      expect(BudgetAlertService.thresholdCrossed(monthToDateExpense: 25000, monthlyBudget: 10000), 1.0);
    });
  });

  group('alert ids', () {
    test('are keyed by month so each threshold fires once per month', () {
      final september = DateTime(2026, 9, 17);
      final october = DateTime(2026, 10, 2);
      expect(BudgetAlertService.warningId(september), 'budget_warning_2026-09');
      expect(BudgetAlertService.exceededId(september), 'budget_exceeded_2026-09');
      expect(BudgetAlertService.warningId(october), isNot(BudgetAlertService.warningId(september)));
    });
  });
}
