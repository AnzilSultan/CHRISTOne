import 'dart:math' as math;

import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/entities/meal_combo.dart';

/// Ranked picks per meal type that respect the student's dietary preference
/// and the per-meal budget derived from their weekly meal budget.
class MealRecommendations {
  final double? weeklyBudget;
  final double? perMealBudget;
  final int mealsPerWeek;
  final bool isVegetarian;
  final bool isJain;
  final Map<MealType, List<Meal>> byType;
  final List<MealCombo> combos;

  const MealRecommendations({
    required this.weeklyBudget,
    required this.perMealBudget,
    required this.mealsPerWeek,
    required this.isVegetarian,
    required this.isJain,
    required this.byType,
    required this.combos,
  });

  /// No weekly meal budget has been set, so nothing can be recommended.
  const MealRecommendations.noBudget({
    this.isVegetarian = false,
    this.isJain = false,
    this.mealsPerWeek = AppConstants.mealsPerWeek,
  })  : weeklyBudget = null,
        perMealBudget = null,
        byType = const {},
        combos = const [];

  bool get hasBudget => perMealBudget != null;

  List<Meal> forType(MealType type) => byType[type] ?? const [];

  /// Meal types that have at least one pick, in display order.
  List<MealType> get typesWithPicks =>
      MealType.values.where((t) => forType(t).isNotEmpty).toList(growable: false);

  bool get isEmpty => typesWithPicks.isEmpty && combos.isEmpty;

  /// Top pick across every type, best score first, de-duplicated.
  List<Meal> get topPicks {
    final seen = <String>{};
    final all = <Meal>[];
    for (final type in MealType.values) {
      for (final meal in forType(type)) {
        if (seen.add(meal.id)) all.add(meal);
      }
    }
    return all;
  }
}

/// Pure ranking logic; no Firestore or Flutter dependencies so it can be unit
/// tested directly.
abstract final class MealRecommendationService {
  static const int defaultPicksPerType = 5;

  /// Budget for a single meal: the weekly meal budget spread evenly across
  /// [mealsPerWeek] (breakfast, lunch and dinner for seven days). Null when
  /// no positive weekly budget is set; the UI must then prompt for one rather
  /// than assume a default.
  static double? perMealBudget(double? weeklyBudget, {int mealsPerWeek = AppConstants.mealsPerWeek}) {
    if (weeklyBudget == null || weeklyBudget <= 0 || mealsPerWeek <= 0) return null;
    return weeklyBudget / mealsPerWeek;
  }

  /// True when [meal] can be recommended to a student with these preferences.
  static bool matchesDiet(Meal meal, {required bool isVegetarian, required bool isJain}) {
    if (isJain && !meal.isJainFriendly) return false;
    if (isVegetarian && !meal.isVeg) return false;
    return true;
  }

  static bool comboMatchesDiet(MealCombo combo, {required bool isVegetarian, required bool isJain}) {
    // Combos carry no Jain flag; a Jain student is only offered veg combos
    // explicitly tagged as Jain-friendly.
    if (isJain) return combo.isVeg && combo.tags.contains('jain');
    if (isVegetarian) return combo.isVeg;
    return true;
  }

  /// Higher is better. Rating dominates; offers, healthy and budget-friendly
  /// flags add small boosts, and a cheaper meal relative to the budget earns a
  /// value bonus so students see savings first among equally rated items.
  static double score(Meal meal, double perMealBudget) {
    final confidence = math.min(1.0, math.log(meal.ratingCount + 1) / math.log(51));
    final rating = meal.rating * (0.6 + 0.4 * confidence);
    final value = perMealBudget > 0 ? (1 - meal.effectivePrice / perMealBudget).clamp(0.0, 1.0) : 0.0;
    return rating +
        value * 0.8 +
        (meal.hasOffer ? 0.4 : 0) +
        (meal.isHealthy ? 0.25 : 0) +
        (meal.isBudgetFriendly ? 0.15 : 0);
  }

  static int _compare(Meal a, Meal b, double budget) {
    final byScore = score(b, budget).compareTo(score(a, budget));
    if (byScore != 0) return byScore;
    final byPrice = a.effectivePrice.compareTo(b.effectivePrice);
    if (byPrice != 0) return byPrice;
    return a.name.compareTo(b.name);
  }

  static MealRecommendations recommend({
    required List<Meal> meals,
    required List<MealCombo> combos,
    required bool isVegetarian,
    required bool isJain,
    required double? weeklyMealBudget,
    int mealsPerWeek = AppConstants.mealsPerWeek,
    int picksPerType = defaultPicksPerType,
  }) {
    final budget = perMealBudget(weeklyMealBudget, mealsPerWeek: mealsPerWeek);
    if (budget == null) {
      return MealRecommendations.noBudget(
        isVegetarian: isVegetarian,
        isJain: isJain,
        mealsPerWeek: mealsPerWeek,
      );
    }

    final eligible = meals
        .where((m) => m.isAvailable)
        .where((m) => matchesDiet(m, isVegetarian: isVegetarian, isJain: isJain))
        .where((m) => m.effectivePrice <= budget)
        .toList();

    final byType = <MealType, List<Meal>>{};
    for (final type in MealType.values) {
      final picks = eligible.where((m) => m.servesAt(type)).toList()
        ..sort((a, b) => _compare(a, b, budget));
      if (picks.isNotEmpty) byType[type] = picks.take(picksPerType).toList(growable: false);
    }

    final comboPicks = combos
        .where((c) => c.isAvailable)
        .where((c) => comboMatchesDiet(c, isVegetarian: isVegetarian, isJain: isJain))
        .where((c) => c.comboPrice <= budget)
        .toList()
      ..sort((a, b) {
        final bySavings = b.savings.compareTo(a.savings);
        if (bySavings != 0) return bySavings;
        final byPrice = a.comboPrice.compareTo(b.comboPrice);
        if (byPrice != 0) return byPrice;
        return a.name.compareTo(b.name);
      });

    return MealRecommendations(
      weeklyBudget: weeklyMealBudget,
      perMealBudget: budget,
      mealsPerWeek: mealsPerWeek,
      isVegetarian: isVegetarian,
      isJain: isJain,
      byType: byType,
      combos: comboPicks.take(picksPerType).toList(growable: false),
    );
  }
}
