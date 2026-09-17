import 'package:christone/core/errors/failures.dart';
import 'package:christone/core/providers/firebase_providers.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/meals/data/repositories/meals_repository.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/entities/meal_combo.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:christone/features/meals/domain/entities/offer.dart';
import 'package:christone/features/meals/domain/entities/vendor.dart';
import 'package:christone/features/meals/domain/repositories/meals_repository_interface.dart';
import 'package:christone/features/meals/domain/services/meal_catalogue_service.dart';
import 'package:christone/features/meals/domain/services/meal_recommendation_service.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ───────────────────────────── Repository ─────────────────────────────

final mealsRepositoryProvider = Provider<IMealsRepository>((ref) {
  return MealsRepository(ref.watch(firestoreProvider));
});

// ───────────────────────────── Catalogue streams ─────────────────────────────

/// One Firestore listener per public collection; every list/filter below is
/// derived in memory from these.
final vendorsProvider = StreamProvider<List<Vendor>>((ref) {
  return ref.watch(mealsRepositoryProvider).watchVendors();
});

final mealsProvider = StreamProvider<List<Meal>>((ref) {
  return ref.watch(mealsRepositoryProvider).watchMeals();
});

final combosProvider = StreamProvider<List<MealCombo>>((ref) {
  return ref.watch(mealsRepositoryProvider).watchCombos();
});

final offersProvider = StreamProvider<List<Offer>>((ref) {
  return ref.watch(mealsRepositoryProvider).watchActiveOffers();
});

/// A single meal for the detail screen. Served from the catalogue stream when
/// it is already loaded, otherwise fetched; a [Failure] is thrown so
/// `ErrorState` can show its message.
final mealDetailProvider = FutureProvider.autoDispose.family<Meal, String>((ref, id) async {
  final cached = ref.watch(mealsProvider).valueOrNull?.firstWhereOrNull((m) => m.id == id);
  if (cached != null) return cached;
  final result = await ref.watch(mealsRepositoryProvider).getMealById(id);
  return result.fold((failure) => throw failure, (meal) => meal);
});

final vendorByIdProvider = Provider.family<Vendor?, String>((ref, id) {
  return ref.watch(vendorsProvider).valueOrNull?.firstWhereOrNull((v) => v.id == id);
});

/// Meals of a vendor that are currently discounted or on the menu (for the
/// vendor section of the detail screen).
final mealsForVendorProvider = Provider.family<List<Meal>, String>((ref, vendorId) {
  final meals = ref.watch(mealsProvider).valueOrNull ?? const <Meal>[];
  return meals.where((m) => m.vendorId == vendorId).toList(growable: false);
});

// ───────────────────────────── Filters (in memory) ─────────────────────────────

final mealSearchQueryProvider = StateProvider<String>((ref) => '');
final mealTypeFilterProvider = StateProvider<MealType?>((ref) => null);
final vendorFilterProvider = StateProvider<String?>((ref) => null);
final dietaryFilterProvider = StateProvider<DietaryFilter>((ref) => DietaryFilter.all);
final healthyOnlyProvider = StateProvider<bool>((ref) => false);
final budgetFriendlyOnlyProvider = StateProvider<bool>((ref) => false);
final offersOnlyProvider = StateProvider<bool>((ref) => false);

final mealFiltersProvider = Provider<MealFilters>((ref) {
  return MealFilters(
    search: ref.watch(mealSearchQueryProvider),
    mealType: ref.watch(mealTypeFilterProvider),
    vendorId: ref.watch(vendorFilterProvider),
    dietary: ref.watch(dietaryFilterProvider),
    healthyOnly: ref.watch(healthyOnlyProvider),
    budgetFriendlyOnly: ref.watch(budgetFriendlyOnlyProvider),
    offersOnly: ref.watch(offersOnlyProvider),
  );
});

/// Resets every catalogue filter to its default.
void clearMealFilters(WidgetRef ref) {
  ref.read(mealSearchQueryProvider.notifier).state = '';
  ref.read(mealTypeFilterProvider.notifier).state = null;
  ref.read(vendorFilterProvider.notifier).state = null;
  ref.read(dietaryFilterProvider.notifier).state = DietaryFilter.all;
  ref.read(healthyOnlyProvider.notifier).state = false;
  ref.read(budgetFriendlyOnlyProvider.notifier).state = false;
  ref.read(offersOnlyProvider.notifier).state = false;
}

final filteredMealsProvider = Provider<AsyncValue<List<Meal>>>((ref) {
  final filters = ref.watch(mealFiltersProvider);
  return ref.watch(mealsProvider).whenData(filters.apply);
});

/// Combos that match the veg / non-veg and healthy filters, available first.
final filteredCombosProvider = Provider<AsyncValue<List<MealCombo>>>((ref) {
  final dietary = ref.watch(dietaryFilterProvider);
  final healthyOnly = ref.watch(healthyOnlyProvider);
  final budgetOnly = ref.watch(budgetFriendlyOnlyProvider);
  return ref.watch(combosProvider).whenData((combos) {
    final result = combos.where((c) {
      if (dietary == DietaryFilter.veg && !c.isVeg) return false;
      if (dietary == DietaryFilter.nonVeg && c.isVeg) return false;
      if (healthyOnly && !c.isHealthy) return false;
      if (budgetOnly && !c.isBudgetFriendly) return false;
      return true;
    }).toList()
      ..sort((a, b) {
        if (a.isAvailable != b.isAvailable) return a.isAvailable ? -1 : 1;
        return b.savings.compareTo(a.savings);
      });
    return result;
  });
});

// ───────────────────────────── Recommendations ─────────────────────────────

/// Picks driven by the signed-in student's dietary preference and their
/// weekly meal budget (per-meal budget = weekly / 21). Without a weekly
/// budget the result has `hasBudget == false` and the UI prompts for one.
final mealRecommendationsProvider = Provider<AsyncValue<MealRecommendations>>((ref) {
  final user = ref.watch(currentUserProvider);
  final mealsAsync = ref.watch(mealsProvider);
  final combosAsync = ref.watch(combosProvider);

  if (mealsAsync.hasError) return AsyncValue.error(mealsAsync.error!, mealsAsync.stackTrace!);
  if (mealsAsync.isLoading && !mealsAsync.hasValue) return const AsyncValue.loading();

  final isJain = user?.mealPreference == 'Jain';
  return AsyncValue.data(
    MealRecommendationService.recommend(
      meals: mealsAsync.valueOrNull ?? const [],
      combos: combosAsync.valueOrNull ?? const [],
      isVegetarian: user?.isVegetarian ?? false,
      isJain: isJain,
      // The canonical weekly-meal-budget selector, kept in one place so this
      // and the Home/Dashboard providers can never disagree.
      weeklyMealBudget: ref.watch(weeklyMealBudgetProvider),
    ),
  );
});

// ───────────────────────────── Price comparison ─────────────────────────────

/// Dishes sold by two or more vendors, biggest possible saving first.
final priceComparisonProvider = Provider<AsyncValue<List<PriceComparison>>>((ref) {
  return ref.watch(mealsProvider).whenData(MealCatalogueService.priceComparisons);
});

final priceComparisonForItemProvider = Provider.family<AsyncValue<PriceComparison?>, String>((ref, itemKey) {
  return ref.watch(priceComparisonProvider).whenData(
        (all) => all.firstWhereOrNull((c) => c.itemKey == itemKey),
      );
});

/// Meals currently discounted, biggest discount first (Offers screen).
final discountedMealsProvider = Provider<AsyncValue<List<Meal>>>((ref) {
  return ref.watch(mealsProvider).whenData(MealCatalogueService.discountedMeals);
});

// ───────────────────────────── Meal plans ─────────────────────────────

/// Live plan for one week (`weekKey` = yyyy-MM-dd of its Monday). Emits null
/// when the student has not planned that week.
final mealPlanForWeekProvider = StreamProvider.family<MealPlan?, String>((ref, weekKey) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(mealsRepositoryProvider).watchMealPlan(uid, weekKey);
});

final currentWeekMealPlanProvider = StreamProvider<MealPlan?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(null);
  final weekKey = MealPlan.weekKeyFor(DateTime.now());
  return ref.watch(mealsRepositoryProvider).watchMealPlan(uid, weekKey);
});

class TodayMealSlot {
  final MealSlotType slot;
  final PlannedMeal? plannedMeal;

  const TodayMealSlot({required this.slot, this.plannedMeal});

  String get slotName => slot.label;
  bool get isPlanned => plannedMeal != null;
}

/// Breakfast, lunch and dinner for today from the current week's plan. Every
/// slot is present so the Home screen can show empties as "not planned".
final todaysMealsProvider = Provider<AsyncValue<List<TodayMealSlot>>>((ref) {
  return ref.watch(currentWeekMealPlanProvider).whenData((plan) {
    final slots = plan?.slotsOn(DateTime.now());
    return MealSlotType.values
        .map((type) => TodayMealSlot(slot: type, plannedMeal: slots?[type]))
        .toList(growable: false);
  });
});

class PlannedVsActual {
  final double? weeklyBudget;
  final double plannedCost;
  final double actualFoodSpend;

  const PlannedVsActual({
    required this.weeklyBudget,
    required this.plannedCost,
    required this.actualFoodSpend,
  });

  bool get hasBudget => (weeklyBudget ?? 0) > 0;

  /// Budget left after actual food spending this week (null without a budget).
  double? get remaining => hasBudget ? weeklyBudget! - actualFoodSpend : null;

  /// Budget left if the whole plan were bought (null without a budget).
  double? get remainingAfterPlan => hasBudget ? weeklyBudget! - plannedCost : null;

  double? get actualUsage => hasBudget ? actualFoodSpend / weeklyBudget! : null;
  double? get plannedUsage => hasBudget ? plannedCost / weeklyBudget! : null;
  bool get isOverBudget => hasBudget && actualFoodSpend > weeklyBudget!;
  bool get isPlanOverBudget => hasBudget && plannedCost > weeklyBudget!;

  /// Actual spend minus the plan: positive means spending ahead of plan.
  double get variance => actualFoodSpend - plannedCost;
}

/// This week's planned meal cost against real Food-category expenses, with
/// the live weekly meal budget from the profile.
final plannedVsActualProvider = Provider<AsyncValue<PlannedVsActual>>((ref) {
  final weeklyBudget = ref.watch(weeklyMealBudgetProvider);
  final planAsync = ref.watch(currentWeekMealPlanProvider);
  final spendAsync = ref.watch(currentWeekFoodSpendProvider);

  if (planAsync.hasError) return AsyncValue.error(planAsync.error!, planAsync.stackTrace!);
  if (spendAsync.hasError) return AsyncValue.error(spendAsync.error!, spendAsync.stackTrace!);
  if (planAsync.isLoading || spendAsync.isLoading) return const AsyncValue.loading();

  return AsyncValue.data(PlannedVsActual(
    weeklyBudget: (weeklyBudget ?? 0) > 0 ? weeklyBudget : null,
    plannedCost: planAsync.valueOrNull?.plannedCost ?? 0,
    actualFoodSpend: spendAsync.valueOrNull ?? 0,
  ));
});

/// Writes a single slot into the given week's plan (creating the plan when
/// absent) and returns null on success or the [Failure].
Future<Failure?> saveSlotToPlan(
  WidgetRef ref, {
  required DateTime weekDate,
  required PlanDay day,
  required MealSlotType slot,
  required Meal meal,
}) async {
  final user = ref.read(currentUserProvider);
  if (user == null) return const ValidationFailure('Please sign in to plan meals.');
  final repository = ref.read(mealsRepositoryProvider);
  final weekKey = MealPlan.weekKeyFor(weekDate);
  final MealPlan? existing;
  try {
    existing = await repository.watchMealPlan(user.uid, weekKey).first;
  } catch (e, st) {
    return mapErrorToFailure(e, st, 'saveSlotToPlan');
  }
  final base = existing ??
      MealPlan.empty(userId: user.uid, date: weekDate, weeklyBudget: user.weeklyMealBudget);
  final updated = base
      .withSlot(day, slot, PlannedMeal.fromMeal(meal))
      .copyWith(weeklyBudget: user.weeklyMealBudget);
  final result = await repository.saveMealPlan(updated);
  return result.fold((failure) => failure, (_) => null);
}
