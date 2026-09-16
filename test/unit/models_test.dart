import 'package:flutter_test/flutter_test.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/domain/entities/budget.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';

void main() {
  group('Transaction entity', () {
    test('TransactionCategory displayName and isExpense', () {
      expect(TransactionCategory.food.displayName, 'Food');
      expect(TransactionCategory.transport.displayName, 'Transport');
      expect(TransactionType.expense.name, 'expense');
      expect(TransactionType.income.name, 'income');
    });

    test('Transaction instantiation', () {
      final t = Transaction(
        id: 'tx1',
        userId: 'user1',
        title: 'Lunch',
        amount: 85.0,
        type: TransactionType.expense,
        category: TransactionCategory.food,
        date: DateTime(2026, 9, 5),
        createdAt: DateTime(2026, 9, 5),
      );

      expect(t.title, 'Lunch');
      expect(t.amount, 85.0);
      expect(t.type, TransactionType.expense);
    });
  });

  group('Budget entity', () {
    test('Budget properties and category map', () {
      final budget = Budget(
        id: 'b1',
        userId: 'u1',
        totalBudget: 5000.0,
        categoryBudgets: const {'food': 2000.0, 'transport': 1000.0},
        monthYear: 'September 2026',
        createdAt: DateTime(2026, 9, 5),
      );

      expect(budget.totalBudget, 5000.0);
      expect(budget.categoryBudgets['food'], 2000.0);
      expect(budget.categoryBudgets['transport'], 1000.0);
    });
  });

  group('Meal entity', () {
    test('Meal properties and tags', () {
      final meal = Meal(
        id: 'm1',
        name: 'Dosa',
        description: 'Crispy dosa',
        vendorName: 'Canteen A',
        vendorLocation: 'Block 1',
        price: 60.0,
        discountedPrice: 50.0,
        category: 'Breakfast',
        tags: const ['veg', 'south-indian'],
        rating: 4.5,
        ratingCount: 120,
        isAvailable: true,
        createdAt: DateTime(2026, 9, 5),
      );

      expect(meal.name, 'Dosa');
      expect(meal.tags.contains('veg'), isTrue);
      expect(meal.discountedPrice, 50.0);
    });
  });
}
