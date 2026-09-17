import 'package:christone/features/meals/domain/entities/meal.dart';

enum DietaryFilter {
  all('All'),
  veg('Veg'),
  nonVeg('Non-Veg');

  const DietaryFilter(this.label);
  final String label;
}

/// In-memory filter state applied over the single meals stream.
class MealFilters {
  final String search;
  final MealType? mealType;
  final String? vendorId;
  final DietaryFilter dietary;
  final bool healthyOnly;
  final bool budgetFriendlyOnly;
  final bool offersOnly;

  const MealFilters({
    this.search = '',
    this.mealType,
    this.vendorId,
    this.dietary = DietaryFilter.all,
    this.healthyOnly = false,
    this.budgetFriendlyOnly = false,
    this.offersOnly = false,
  });

  static const MealFilters none = MealFilters();

  bool get isActive =>
      search.trim().isNotEmpty ||
      mealType != null ||
      vendorId != null ||
      dietary != DietaryFilter.all ||
      healthyOnly ||
      budgetFriendlyOnly ||
      offersOnly;

  bool matches(Meal meal) {
    if (mealType != null && !meal.servesAt(mealType!)) return false;
    if (vendorId != null && meal.vendorId != vendorId) return false;
    if (dietary == DietaryFilter.veg && !meal.isVeg) return false;
    if (dietary == DietaryFilter.nonVeg && meal.isVeg) return false;
    if (healthyOnly && !meal.isHealthy) return false;
    if (budgetFriendlyOnly && !meal.isBudgetFriendly) return false;
    if (offersOnly && !meal.hasOffer) return false;
    final q = search.trim().toLowerCase();
    if (q.isNotEmpty) {
      final haystack = [
        meal.name,
        meal.vendorName,
        meal.vendorLocation,
        meal.description,
        ...meal.tags,
      ].join(' ').toLowerCase();
      if (!haystack.contains(q)) return false;
    }
    return true;
  }

  /// Available meals first, then by name, so unavailable items stay visible
  /// (greyed out) at the bottom instead of vanishing.
  List<Meal> apply(Iterable<Meal> meals) {
    final result = meals.where(matches).toList()
      ..sort((a, b) {
        if (a.isAvailable != b.isAvailable) return a.isAvailable ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return result;
  }
}

/// The same dish sold by several vendors, cheapest first.
class PriceComparison {
  final String itemKey;
  final String displayName;
  final List<Meal> options;

  const PriceComparison({
    required this.itemKey,
    required this.displayName,
    required this.options,
  });

  Meal get cheapest => options.first;
  Meal get priciest => options.last;
  double get maxSaving => priciest.effectivePrice - cheapest.effectivePrice;
  int get vendorCount => options.map((m) => m.vendorId).toSet().length;
}

abstract final class MealCatalogueService {
  /// Groups meals by [Meal.itemKey] and keeps only dishes sold by two or more
  /// vendors. Unavailable items are excluded because they cannot be bought.
  static List<PriceComparison> priceComparisons(Iterable<Meal> meals) {
    final groups = <String, List<Meal>>{};
    for (final meal in meals) {
      final key = meal.itemKey.trim();
      if (key.isEmpty || !meal.isAvailable) continue;
      groups.putIfAbsent(key, () => []).add(meal);
    }
    final result = <PriceComparison>[];
    for (final entry in groups.entries) {
      final vendors = entry.value.map((m) => m.vendorId).toSet();
      if (vendors.length < 2) continue;
      final options = entry.value.toList()
        ..sort((a, b) {
          final byPrice = a.effectivePrice.compareTo(b.effectivePrice);
          return byPrice != 0 ? byPrice : a.vendorName.compareTo(b.vendorName);
        });
      result.add(PriceComparison(
        itemKey: entry.key,
        displayName: _displayName(options),
        options: options,
      ));
    }
    result.sort((a, b) {
      final bySaving = b.maxSaving.compareTo(a.maxSaving);
      return bySaving != 0 ? bySaving : a.displayName.compareTo(b.displayName);
    });
    return result;
  }

  /// Shortest name among the options (vendors often suffix their own branding).
  static String _displayName(List<Meal> options) =>
      options.map((m) => m.name).reduce((a, b) => a.length <= b.length ? a : b);

  /// Meals currently discounted, biggest discount first.
  static List<Meal> discountedMeals(Iterable<Meal> meals) {
    final result = meals.where((m) => m.hasOffer && m.isAvailable).toList()
      ..sort((a, b) {
        final byPercent = b.discountPercent.compareTo(a.discountPercent);
        return byPercent != 0 ? byPercent : a.name.compareTo(b.name);
      });
    return result;
  }
}
