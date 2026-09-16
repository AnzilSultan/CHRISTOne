import '../entities/meal.dart';

class MealCombo {
  final String title;
  final List<Meal> meals;
  final double totalPrice;
  final double originalPrice;
  final double savings;
  final String cafeteria;
  final bool isVeg;
  final bool isHealthy;

  const MealCombo({
    required this.title,
    required this.meals,
    required this.totalPrice,
    required this.originalPrice,
    required this.savings,
    required this.cafeteria,
    required this.isVeg,
    required this.isHealthy,
  });
}

class MealRecommendationService {
  /// Generates dynamic meal combos and individual meal recommendations that fit strictly within [targetBudget].
  static List<MealCombo> recommendCombos({
    required List<Meal> availableMeals,
    required double targetBudget,
    String? preference, // 'all', 'veg', 'nonVeg'
    bool healthyOnly = false,
  }) {
    if (availableMeals.isEmpty || targetBudget <= 0) return [];

    // Filter available meals by dietary preference and healthiness
    final filtered = availableMeals.where((m) {
      if (!m.isAvailable) return false;

      if (healthyOnly && !m.isHealthyOption) return false;

      if (preference != null && preference.isNotEmpty && preference.toLowerCase() != 'all') {
        if (preference.toLowerCase() == 'veg' && !m.isVeg) return false;
        if (preference.toLowerCase() == 'nonveg' && m.isVeg) return false;
      }

      return true;
    }).toList();

    final List<MealCombo> combos = [];

    // 1. Single full-meal combinations that fit budget
    for (final meal in filtered) {
      if (meal.effectivePrice <= targetBudget) {
        final original = meal.price;
        final total = meal.effectivePrice;
        combos.add(
          MealCombo(
            title: '${meal.name} Special',
            meals: [meal],
            totalPrice: total,
            originalPrice: original,
            savings: (original - total).clamp(0.0, double.infinity),
            cafeteria: meal.cafeteria,
            isVeg: meal.isVeg,
            isHealthy: meal.isHealthyOption,
          ),
        );
      }
    }

    // 2. Pairings: Main course + Snack/Beverage in same or nearby cafeteria
    final mains = filtered.where((m) => m.category == 'lunch' || m.category == 'dinner' || m.category == 'breakfast').toList();
    final sides = filtered.where((m) => m.category == 'snack' || m.category == 'beverage').toList();

    for (final main in mains) {
      for (final side in sides) {
        final comboPrice = main.effectivePrice + side.effectivePrice;
        if (comboPrice <= targetBudget) {
          final original = main.price + side.price;
          combos.add(
            MealCombo(
              title: '${main.name} + ${side.name}',
              meals: [main, side],
              totalPrice: comboPrice,
              originalPrice: original,
              savings: (original - comboPrice).clamp(0.0, double.infinity),
              cafeteria: main.cafeteria,
              isVeg: main.isVeg && side.isVeg,
              isHealthy: main.isHealthyOption && side.isHealthyOption,
            ),
          );
        }
      }
    }

    // Sort combos: Highest rating & savings first, closest to budget utilization
    combos.sort((a, b) {
      final aRating = a.meals.fold(0.0, (acc, m) => acc + m.rating) / a.meals.length;
      final bRating = b.meals.fold(0.0, (acc, m) => acc + m.rating) / b.meals.length;

      if (a.savings != b.savings) {
        return b.savings.compareTo(a.savings);
      }
      return bRating.compareTo(aRating);
    });

    return combos;
  }

  /// Preset recommendation for ₹100 budget
  static List<MealCombo> getRecommendationsFor100(
    List<Meal> meals, {
    String? preference,
    bool healthyOnly = false,
  }) {
    return recommendCombos(
      availableMeals: meals,
      targetBudget: 100.0,
      preference: preference,
      healthyOnly: healthyOnly,
    );
  }

  /// Preset recommendation for ₹150 budget
  static List<MealCombo> getRecommendationsFor150(
    List<Meal> meals, {
    String? preference,
    bool healthyOnly = false,
  }) {
    return recommendCombos(
      availableMeals: meals,
      targetBudget: 150.0,
      preference: preference,
      healthyOnly: healthyOnly,
    );
  }

  /// Preset recommendation for ₹200 budget
  static List<MealCombo> getRecommendationsFor200(
    List<Meal> meals, {
    String? preference,
    bool healthyOnly = false,
  }) {
    return recommendCombos(
      availableMeals: meals,
      targetBudget: 200.0,
      preference: preference,
      healthyOnly: healthyOnly,
    );
  }
}
