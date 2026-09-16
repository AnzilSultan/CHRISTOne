import 'package:flutter_test/flutter_test.dart';
import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/domain/entities/budget.dart';
import 'package:christone/features/dashboard/domain/services/financial_insight_service.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/services/meal_recommendation_service.dart';

void main() {
  group('Sprint 2 Financial Dashboard Core Calculations (AN S2 01 - AN S2 13)', () {
    test('Total Savings = Total Income - Total Expenses with prescribed audit scenario', () {
      final now = DateTime.now();
      final List<Transaction> transactions = [
        Transaction(
          id: '1',
          userId: 'user_123',
          title: 'Monthly Allowance',
          amount: 10000.0,
          type: TransactionType.income,
          category: TransactionCategory.income,
          date: now,
          createdAt: now,
        ),
        Transaction(
          id: '2',
          userId: 'user_123',
          title: 'Cafeteria Lunches',
          amount: 2000.0,
          type: TransactionType.expense,
          category: TransactionCategory.food,
          date: now,
          createdAt: now,
        ),
        Transaction(
          id: '3',
          userId: 'user_123',
          title: 'Bus Pass',
          amount: 1000.0,
          type: TransactionType.expense,
          category: TransactionCategory.transport,
          date: now,
          createdAt: now,
        ),
        Transaction(
          id: '4',
          userId: 'user_123',
          title: 'Textbooks',
          amount: 500.0,
          type: TransactionType.expense,
          category: TransactionCategory.education,
          date: now,
          createdAt: now,
        ),
        Transaction(
          id: '5',
          userId: 'user_123',
          title: 'Movie Night',
          amount: 1000.0,
          type: TransactionType.expense,
          category: TransactionCategory.entertainment,
          date: now,
          createdAt: now,
        ),
      ];

      final totalIncome = transactions
          .where((t) => t.type == TransactionType.income)
          .fold<double>(0.0, (sum, t) => sum + t.amount);

      final totalExpenses = transactions
          .where((t) => t.type == TransactionType.expense)
          .fold<double>(0.0, (sum, t) => sum + t.amount);

      final savings = totalIncome - totalExpenses;

      // Verification of prescribed test:
      // Income = ₹10,000
      // Food = ₹2,000, Transport = ₹1,000, Academics = ₹500, Leisure = ₹1,000
      // Expected: Total Expenses = ₹4,500, Savings = ₹5,500
      expect(totalIncome, equals(10000.0));
      expect(totalExpenses, equals(4500.0));
      expect(savings, equals(5500.0));

      final budget = Budget(
        id: 'b1',
        userId: 'user_123',
        totalBudget: 8000.0,
        categoryBudgets: const {},
        monthYear: '2026-09',
        createdAt: now,
      );

      // Test FinancialInsightService generates real dynamic insights
      final insights = FinancialInsightService.generateInsights(
        transactions: transactions,
        budget: budget,
        totalIncome: totalIncome,
        totalExpense: totalExpenses,
      );

      expect(insights, isNotEmpty);
      expect(insights.any((i) => i.title.contains('Savings Rate')), isTrue);
      expect(insights.any((i) => i.title.contains('Top Expenditure')), isTrue);
    });

    test('FinancialInsightService dynamic response when values change', () {
      final now = DateTime.now();
      final List<Transaction> deficitTransactions = [
        Transaction(
          id: '1',
          userId: 'user_123',
          title: 'Part-time gig',
          amount: 3000.0,
          type: TransactionType.income,
          category: TransactionCategory.income,
          date: now,
          createdAt: now,
        ),
        Transaction(
          id: '2',
          userId: 'user_123',
          title: 'Rent & Food',
          amount: 5000.0,
          type: TransactionType.expense,
          category: TransactionCategory.food,
          date: now,
          createdAt: now,
        ),
      ];

      final budget = Budget(
        id: 'b2',
        userId: 'user_123',
        totalBudget: 4000.0,
        categoryBudgets: const {},
        monthYear: '2026-09',
        createdAt: now,
      );

      final insights = FinancialInsightService.generateInsights(
        transactions: deficitTransactions,
        budget: budget,
        totalIncome: 3000.0,
        totalExpense: 5000.0,
      );

      expect(insights.any((i) => i.title == 'Spending Exceeds Income'), isTrue);
      expect(insights.any((i) => i.title == 'Budget Alert'), isTrue);
    });
  });

  group('Sprint 2 Campus Combos Recommendation Engine (AL S2 01 - AL S2 11)', () {
    final sampleMeals = [
      Meal(
        id: '1',
        name: 'South Indian Thali',
        description: 'Rice, Sambar, Rasam, Curd',
        vendorName: 'Central Kitchen',
        vendorLocation: 'Central Cafeteria',
        price: 60.0,
        category: 'lunch',
        tags: const ['lunch', 'veg', 'healthy'],
        rating: 4.5,
        createdAt: DateTime.now(),
        cafeteria: 'Central Cafeteria',
        foodPreference: 'veg',
        isHealthy: true,
      ),
      Meal(
        id: '2',
        name: 'Filter Coffee',
        description: 'Fresh decoction',
        vendorName: 'Central Kitchen',
        vendorLocation: 'Central Cafeteria',
        price: 15.0,
        category: 'beverage',
        tags: const ['beverage', 'veg'],
        rating: 4.8,
        createdAt: DateTime.now(),
        cafeteria: 'Central Cafeteria',
        foodPreference: 'veg',
      ),
      Meal(
        id: '3',
        name: 'Chicken Roll',
        description: 'Grilled roll',
        vendorName: 'Ivy Kitchen',
        vendorLocation: 'Ivy Hall',
        price: 90.0,
        category: 'snack',
        tags: const ['snack', 'nonVeg'],
        rating: 4.2,
        createdAt: DateTime.now(),
        cafeteria: 'Ivy Hall',
        foodPreference: 'nonVeg',
      ),
      Meal(
        id: '4',
        name: 'Fruit Salad',
        description: 'Assorted seasonal fruits',
        vendorName: 'Juice Bar',
        vendorLocation: 'Central Cafeteria',
        price: 40.0,
        category: 'snack',
        tags: const ['snack', 'veg', 'healthy'],
        rating: 4.6,
        createdAt: DateTime.now(),
        cafeteria: 'Central Cafeteria',
        foodPreference: 'veg',
        isHealthy: true,
      ),
    ];

    test('Recommends valid budget combos under specified budget', () {
      final combos100 = MealRecommendationService.recommendCombos(
        availableMeals: sampleMeals,
        targetBudget: 100.0,
      );

      expect(combos100, isNotEmpty);
      for (final combo in combos100) {
        expect(combo.totalPrice, lessThanOrEqualTo(100.0));
      }

      // Change budget to 150 - should return combinations within 150
      final combos150 = MealRecommendationService.recommendCombos(
        availableMeals: sampleMeals,
        targetBudget: 150.0,
      );
      expect(combos150, isNotEmpty);
      for (final combo in combos150) {
        expect(combo.totalPrice, lessThanOrEqualTo(150.0));
      }
    });

    test('Dietary and healthy filtering logic', () {
      // Veg only
      final vegCombos = MealRecommendationService.recommendCombos(
        availableMeals: sampleMeals,
        targetBudget: 150.0,
        preference: 'veg',
      );
      for (final combo in vegCombos) {
        for (final item in combo.meals) {
          expect(item.isVeg, isTrue);
        }
      }

      // Healthy only
      final healthyCombos = MealRecommendationService.recommendCombos(
        availableMeals: sampleMeals,
        targetBudget: 150.0,
        healthyOnly: true,
      );
      for (final combo in healthyCombos) {
        for (final item in combo.meals) {
          expect(item.isHealthyOption, isTrue);
        }
      }
    });
  });

  group('Sprint 2 Campus Connect Statuses and Workflow (AU S2 01 - AU S2 13)', () {
    test('Application statuses match all 4 required states with valid display names', () {
      expect(ApplicationStatus.applied.displayName, equals('Applied'));
      expect(ApplicationStatus.underReview.displayName, equals('Under Review'));
      expect(ApplicationStatus.selected.displayName, equals('Selected'));
      expect(ApplicationStatus.notSelected.displayName, equals('Not Selected'));
    });
  });
}
