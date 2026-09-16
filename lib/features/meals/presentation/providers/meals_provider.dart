import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/meal.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/repositories/meals_repository_interface.dart';
import '../../data/repositories/meals_repository.dart';
import '../../domain/services/meal_recommendation_service.dart';

final mealsRepositoryProvider = Provider<IMealsRepository>((ref) {
  return MealsRepository(FirebaseFirestore.instance);
});

final selectedCategoryProvider = StateProvider<String?>((ref) => null);
final mealSearchProvider = StateProvider<String>((ref) => '');
final selectedFoodPreferenceProvider = StateProvider<String>((ref) => 'All'); // 'All', 'Veg', 'NonVeg'
final healthyFilterProvider = StateProvider<bool>((ref) => false);
final selectedBudgetComboProvider = StateProvider<double?>((ref) => null); // null, 100.0, 150.0, 200.0

final mealsProvider = StreamProvider<List<Meal>>((ref) {
  final repository = ref.watch(mealsRepositoryProvider);
  return repository.watchMeals();
});

final filteredMealsProvider = StreamProvider<List<Meal>>((ref) {
  final repository = ref.watch(mealsRepositoryProvider);
  final category = ref.watch(selectedCategoryProvider);
  final searchQuery = ref.watch(mealSearchProvider);
  final preference = ref.watch(selectedFoodPreferenceProvider);
  final healthyOnly = ref.watch(healthyFilterProvider);
  
  return repository.watchMeals(
    category: category,
    searchQuery: searchQuery,
  ).map((meals) {
    return meals.where((meal) {
      if (healthyOnly && !meal.isHealthyOption) return false;
      if (preference == 'Veg' && !meal.isVeg) return false;
      if (preference == 'NonVeg' && meal.isVeg) return false;
      return true;
    }).toList();
  });
});

final recommendedCombosProvider = Provider<List<MealCombo>>((ref) {
  final mealsAsync = ref.watch(mealsProvider);
  final targetBudget = ref.watch(selectedBudgetComboProvider);
  final preference = ref.watch(selectedFoodPreferenceProvider);
  final healthyOnly = ref.watch(healthyFilterProvider);

  if (targetBudget == null) return [];

  final meals = mealsAsync.valueOrNull ?? [];
  return MealRecommendationService.recommendCombos(
    availableMeals: meals,
    targetBudget: targetBudget,
    preference: preference,
    healthyOnly: healthyOnly,
  );
});

final mealDetailProvider = FutureProvider.family<Meal, String>((ref, id) async {
  final repository = ref.watch(mealsRepositoryProvider);
  final result = await repository.getMealById(id);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (meal) => meal,
  );
});

final mealsByCategoryProvider = FutureProvider.family<List<Meal>, String>((ref, category) async {
  final repository = ref.watch(mealsRepositoryProvider);
  final result = await repository.getMealsByCategory(category);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (meals) => meals,
  );
});

final currentMealPlanProvider = FutureProvider.family<MealPlan, String>((ref, userId) async {
  final repository = ref.watch(mealsRepositoryProvider);
  final result = await repository.getCurrentMealPlan(userId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (plan) => plan,
  );
});

final offersProvider = FutureProvider<List<Meal>>((ref) async {
  final repository = ref.watch(mealsRepositoryProvider);
  final result = await repository.getOffersAndDeals();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (meals) => meals,
  );
});
