import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/entities/meal_combo.dart';
import 'package:christone/features/meals/domain/services/meal_recommendation_service.dart';
import 'package:flutter_test/flutter_test.dart';

Meal meal({
  required String id,
  double price = 40,
  double? discountedPrice,
  List<MealType> mealTypes = const [MealType.lunch],
  bool isVeg = true,
  bool isJainFriendly = false,
  bool isHealthy = false,
  bool isBudgetFriendly = false,
  double rating = 4.0,
  int ratingCount = 50,
  bool isAvailable = true,
}) {
  return Meal(
    id: id,
    name: id,
    description: '',
    itemKey: id,
    vendorId: 'v1',
    vendorName: 'Vendor',
    vendorLocation: 'Block 1',
    price: price,
    discountedPrice: discountedPrice,
    mealTypes: mealTypes,
    isVeg: isVeg,
    isJainFriendly: isJainFriendly,
    isHealthy: isHealthy,
    isBudgetFriendly: isBudgetFriendly,
    rating: rating,
    ratingCount: ratingCount,
    isAvailable: isAvailable,
  );
}

MealCombo combo({
  required String id,
  required double comboPrice,
  double? originalPrice,
  bool isVeg = true,
  List<String> tags = const [],
  bool isAvailable = true,
}) {
  return MealCombo(
    id: id,
    name: id,
    description: '',
    comboPrice: comboPrice,
    originalPrice: originalPrice ?? comboPrice + 10,
    isVeg: isVeg,
    tags: tags,
    isAvailable: isAvailable,
  );
}

MealRecommendations recommend({
  required List<Meal> meals,
  List<MealCombo> combos = const [],
  bool isVegetarian = false,
  bool isJain = false,
  double? weeklyMealBudget = 1050,
  int picksPerType = MealRecommendationService.defaultPicksPerType,
}) {
  return MealRecommendationService.recommend(
    meals: meals,
    combos: combos,
    isVegetarian: isVegetarian,
    isJain: isJain,
    weeklyMealBudget: weeklyMealBudget,
    picksPerType: picksPerType,
  );
}

void main() {
  group('per-meal budget derivation', () {
    test('divides the weekly budget across 21 meals', () {
      expect(AppConstants.mealsPerWeek, 21);
      expect(MealRecommendationService.perMealBudget(1050), 50);
      expect(MealRecommendationService.perMealBudget(2100), 100);
    });

    test('is null without a positive weekly budget', () {
      expect(MealRecommendationService.perMealBudget(null), isNull);
      expect(MealRecommendationService.perMealBudget(0), isNull);
      expect(MealRecommendationService.perMealBudget(-500), isNull);
    });

    test('honours a custom meals-per-week divisor', () {
      expect(MealRecommendationService.perMealBudget(700, mealsPerWeek: 14), 50);
      expect(MealRecommendationService.perMealBudget(700, mealsPerWeek: 0), isNull);
    });

    test('no budget yields an explicit no-budget result instead of a default', () {
      final result = recommend(
        meals: [meal(id: 'cheap', price: 10)],
        combos: [combo(id: 'c', comboPrice: 10)],
        weeklyMealBudget: null,
      );
      expect(result.hasBudget, isFalse);
      expect(result.perMealBudget, isNull);
      expect(result.weeklyBudget, isNull);
      expect(result.byType, isEmpty);
      expect(result.combos, isEmpty);
      expect(result.isEmpty, isTrue);
    });
  });

  group('budget filtering', () {
    test('keeps only meals whose effective price fits the per-meal budget', () {
      final result = recommend(meals: [
        meal(id: 'under', price: 45),
        meal(id: 'exact', price: 50),
        meal(id: 'over', price: 55),
        meal(id: 'discounted', price: 60, discountedPrice: 48),
      ]);
      final ids = result.forType(MealType.lunch).map((m) => m.id).toList();
      expect(ids, containsAll(['under', 'exact', 'discounted']));
      expect(ids, isNot(contains('over')));
    });

    test('excludes unavailable meals even when they fit the budget', () {
      final result = recommend(meals: [
        meal(id: 'available', price: 20),
        meal(id: 'sold-out', price: 20, isAvailable: false),
      ]);
      expect(result.forType(MealType.lunch).map((m) => m.id), ['available']);
    });

    test('filters combos by the same per-meal budget', () {
      final result = recommend(
        meals: const [],
        combos: [
          combo(id: 'fits', comboPrice: 50),
          combo(id: 'too-much', comboPrice: 51),
          combo(id: 'unavailable', comboPrice: 30, isAvailable: false),
        ],
      );
      expect(result.combos.map((c) => c.id), ['fits']);
    });
  });

  group('dietary filtering', () {
    final catalogue = [
      meal(id: 'veg-jain', isJainFriendly: true),
      meal(id: 'veg-only'),
      meal(id: 'non-veg', isVeg: false),
    ];

    test('omnivores see everything', () {
      final result = recommend(meals: catalogue);
      expect(result.forType(MealType.lunch).length, 3);
    });

    test('vegetarians never see non-veg meals', () {
      final result = recommend(meals: catalogue, isVegetarian: true);
      final ids = result.forType(MealType.lunch).map((m) => m.id);
      expect(ids, containsAll(['veg-jain', 'veg-only']));
      expect(ids, isNot(contains('non-veg')));
    });

    test('Jain students only see Jain-friendly meals', () {
      final result = recommend(meals: catalogue, isVegetarian: true, isJain: true);
      expect(result.forType(MealType.lunch).map((m) => m.id), ['veg-jain']);
    });

    test('matchesDiet mirrors the filter rules', () {
      final nonVeg = meal(id: 'nv', isVeg: false);
      final vegNotJain = meal(id: 'v');
      final jain = meal(id: 'j', isJainFriendly: true);
      expect(MealRecommendationService.matchesDiet(nonVeg, isVegetarian: false, isJain: false), isTrue);
      expect(MealRecommendationService.matchesDiet(nonVeg, isVegetarian: true, isJain: false), isFalse);
      expect(MealRecommendationService.matchesDiet(vegNotJain, isVegetarian: true, isJain: true), isFalse);
      expect(MealRecommendationService.matchesDiet(jain, isVegetarian: true, isJain: true), isTrue);
    });

    test('combos follow veg and Jain preferences', () {
      final combos = [
        combo(id: 'nv', comboPrice: 40, isVeg: false),
        combo(id: 'veg', comboPrice: 40),
        combo(id: 'jain', comboPrice: 40, tags: const ['jain']),
      ];
      expect(recommend(meals: const [], combos: combos).combos.length, 3);
      expect(
        recommend(meals: const [], combos: combos, isVegetarian: true).combos.map((c) => c.id),
        unorderedEquals(['veg', 'jain']),
      );
      expect(
        recommend(meals: const [], combos: combos, isVegetarian: true, isJain: true).combos.map((c) => c.id),
        ['jain'],
      );
    });
  });

  group('ranking', () {
    test('higher rated meals come first', () {
      final result = recommend(meals: [
        meal(id: 'ok', rating: 3.5, ratingCount: 200),
        meal(id: 'great', rating: 4.8, ratingCount: 200),
        meal(id: 'good', rating: 4.2, ratingCount: 200),
      ]);
      expect(result.forType(MealType.lunch).map((m) => m.id), ['great', 'good', 'ok']);
    });

    test('among equally rated meals the cheaper one ranks higher', () {
      final result = recommend(meals: [
        meal(id: 'pricier', price: 48),
        meal(id: 'cheaper', price: 20),
      ]);
      expect(result.forType(MealType.lunch).first.id, 'cheaper');
    });

    test('an offer, healthy or budget-friendly flag boosts the score', () {
      final plain = meal(id: 'plain', price: 40);
      final onOffer = meal(id: 'offer', price: 50, discountedPrice: 40);
      final healthy = meal(id: 'healthy', price: 40, isHealthy: true);
      final budget = meal(id: 'budget', price: 40, isBudgetFriendly: true);
      final plainScore = MealRecommendationService.score(plain, 50);
      expect(MealRecommendationService.score(onOffer, 50), greaterThan(plainScore));
      expect(MealRecommendationService.score(healthy, 50), greaterThan(plainScore));
      expect(MealRecommendationService.score(budget, 50), greaterThan(plainScore));
    });

    test('a rating backed by few reviews counts for less', () {
      final trusted = meal(id: 'trusted', rating: 4.5, ratingCount: 500);
      final unproven = meal(id: 'unproven', rating: 4.5, ratingCount: 1);
      expect(
        MealRecommendationService.score(trusted, 50),
        greaterThan(MealRecommendationService.score(unproven, 50)),
      );
    });

    test('limits picks per type and groups by every served meal type', () {
      final meals = [
        for (var i = 0; i < 8; i++)
          meal(id: 'b$i', mealTypes: const [MealType.breakfast], rating: 3 + i * 0.2),
        meal(id: 'both', mealTypes: const [MealType.lunch, MealType.dinner]),
      ];
      final result = recommend(meals: meals, picksPerType: 3);
      expect(result.forType(MealType.breakfast).length, 3);
      expect(result.forType(MealType.breakfast).first.id, 'b7');
      expect(result.forType(MealType.lunch).map((m) => m.id), ['both']);
      expect(result.forType(MealType.dinner).map((m) => m.id), ['both']);
      expect(result.forType(MealType.snack), isEmpty);
      expect(result.typesWithPicks, [MealType.breakfast, MealType.lunch, MealType.dinner]);
    });

    test('topPicks de-duplicates meals served at several types', () {
      final result = recommend(meals: [
        meal(id: 'both', mealTypes: const [MealType.lunch, MealType.dinner]),
        meal(id: 'lunch-only'),
      ]);
      expect(result.topPicks.map((m) => m.id), ['both', 'lunch-only']);
    });

    test('combos rank by savings, then price', () {
      final result = recommend(
        meals: const [],
        combos: [
          combo(id: 'small-saving', comboPrice: 40, originalPrice: 45),
          combo(id: 'big-saving', comboPrice: 45, originalPrice: 70),
          combo(id: 'same-saving-cheaper', comboPrice: 30, originalPrice: 35),
        ],
      );
      expect(result.combos.map((c) => c.id), ['big-saving', 'same-saving-cheaper', 'small-saving']);
    });

    test('result carries the inputs it was computed from', () {
      final result = recommend(meals: const [], isVegetarian: true, weeklyMealBudget: 2100);
      expect(result.weeklyBudget, 2100);
      expect(result.perMealBudget, 100);
      expect(result.mealsPerWeek, AppConstants.mealsPerWeek);
      expect(result.isVegetarian, isTrue);
      expect(result.isJain, isFalse);
      expect(result.hasBudget, isTrue);
      expect(result.isEmpty, isTrue);
    });
  });
}
