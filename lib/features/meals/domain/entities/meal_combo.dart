import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:collection/collection.dart';

/// A bundled deal from `combos/{id}`. Some combos combine items from two
/// vendors, in which case [vendorIds] has more than one entry.
class MealCombo {
  final String id;
  final String name;
  final String description;
  final MealType? mealType;
  final List<String> mealIds;
  final List<String> mealNames;
  final List<String> vendorIds;
  final List<String> vendorNames;
  final double comboPrice;
  final double originalPrice;
  final bool isVeg;
  final bool isHealthy;
  final bool isBudgetFriendly;
  final List<String> tags;
  final bool isAvailable;
  final DateTime? createdAt;

  const MealCombo({
    required this.id,
    required this.name,
    required this.description,
    this.mealType,
    this.mealIds = const [],
    this.mealNames = const [],
    this.vendorIds = const [],
    this.vendorNames = const [],
    required this.comboPrice,
    required this.originalPrice,
    this.isVeg = true,
    this.isHealthy = false,
    this.isBudgetFriendly = false,
    this.tags = const [],
    this.isAvailable = true,
    this.createdAt,
  });

  double get savings => originalPrice > comboPrice ? originalPrice - comboPrice : 0;

  int get discountPercent {
    if (originalPrice <= 0 || savings <= 0) return 0;
    return ((savings / originalPrice) * 100).round();
  }

  bool get isCrossVendor => vendorIds.toSet().length > 1;

  String get vendorLabel => vendorNames.toSet().join(' + ');

  String get itemsLabel => mealNames.join(' + ');

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    const eq = DeepCollectionEquality();
    return other is MealCombo &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.mealType == mealType &&
        eq.equals(other.mealIds, mealIds) &&
        eq.equals(other.mealNames, mealNames) &&
        eq.equals(other.vendorIds, vendorIds) &&
        eq.equals(other.vendorNames, vendorNames) &&
        other.comboPrice == comboPrice &&
        other.originalPrice == originalPrice &&
        other.isVeg == isVeg &&
        other.isHealthy == isHealthy &&
        other.isBudgetFriendly == isBudgetFriendly &&
        eq.equals(other.tags, tags) &&
        other.isAvailable == isAvailable &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(id, name, mealType, comboPrice, originalPrice, isVeg, isAvailable);

  @override
  String toString() => 'MealCombo($id, $name, ${comboPrice.toStringAsFixed(0)})';
}
