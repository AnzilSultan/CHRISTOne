import 'package:collection/collection.dart';

/// The part of the day a catalogue item is served in. Stored as the lower-case
/// enum name in `meals.mealTypes` and `combos.mealType`.
enum MealType {
  breakfast('Breakfast', 'Morning'),
  lunch('Lunch', 'Midday'),
  dinner('Dinner', 'Evening'),
  snack('Snack', 'Anytime'),
  beverage('Beverage', 'Anytime');

  const MealType(this.label, this.timeHint);

  final String label;
  final String timeHint;

  static MealType? parse(String? raw) {
    if (raw == null) return null;
    final key = raw.trim().toLowerCase();
    return MealType.values.firstWhereOrNull((t) => t.name == key);
  }

  static List<MealType> parseList(dynamic raw) {
    if (raw is! List) return const [];
    return raw.map((e) => parse(e?.toString())).nonNulls.toSet().toList(growable: false);
  }
}

/// A catalogue item sold by one vendor. The same dish sold by several vendors
/// shares an [itemKey] so prices can be compared across the campus.
class Meal {
  final String id;
  final String name;
  final String description;
  final String itemKey;
  final String vendorId;
  final String vendorName;
  final String vendorLocation;
  final double price;
  final double? discountedPrice;
  final String? offerLabel;
  final List<MealType> mealTypes;
  final bool isVeg;
  final bool isJainFriendly;
  final bool isHealthy;
  final bool isBudgetFriendly;
  final List<String> tags;
  final double rating;
  final int ratingCount;
  final String? imageUrl;
  final bool isAvailable;
  final DateTime? createdAt;

  const Meal({
    required this.id,
    required this.name,
    required this.description,
    required this.itemKey,
    required this.vendorId,
    required this.vendorName,
    required this.vendorLocation,
    required this.price,
    this.discountedPrice,
    this.offerLabel,
    this.mealTypes = const [],
    this.isVeg = true,
    this.isJainFriendly = false,
    this.isHealthy = false,
    this.isBudgetFriendly = false,
    this.tags = const [],
    this.rating = 0,
    this.ratingCount = 0,
    this.imageUrl,
    this.isAvailable = true,
    this.createdAt,
  });

  /// True when a discounted price lower than the list price is set.
  bool get hasOffer => discountedPrice != null && discountedPrice! < price;

  /// What the student actually pays right now.
  double get effectivePrice => hasOffer ? discountedPrice! : price;

  /// Whole-number discount percentage, 0 when there is no offer.
  int get discountPercent {
    if (!hasOffer || price <= 0) return 0;
    return (((price - discountedPrice!) / price) * 100).round();
  }

  double get discountAmount => hasOffer ? price - discountedPrice! : 0;

  bool servesAt(MealType type) => mealTypes.contains(type);

  /// Meal types that map to a planner slot (breakfast, lunch or dinner).
  bool get isMainCourse =>
      servesAt(MealType.breakfast) || servesAt(MealType.lunch) || servesAt(MealType.dinner);

  Meal copyWith({
    String? id,
    String? name,
    String? description,
    String? itemKey,
    String? vendorId,
    String? vendorName,
    String? vendorLocation,
    double? price,
    double? discountedPrice,
    String? offerLabel,
    List<MealType>? mealTypes,
    bool? isVeg,
    bool? isJainFriendly,
    bool? isHealthy,
    bool? isBudgetFriendly,
    List<String>? tags,
    double? rating,
    int? ratingCount,
    String? imageUrl,
    bool? isAvailable,
    DateTime? createdAt,
  }) {
    return Meal(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      itemKey: itemKey ?? this.itemKey,
      vendorId: vendorId ?? this.vendorId,
      vendorName: vendorName ?? this.vendorName,
      vendorLocation: vendorLocation ?? this.vendorLocation,
      price: price ?? this.price,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      offerLabel: offerLabel ?? this.offerLabel,
      mealTypes: mealTypes ?? this.mealTypes,
      isVeg: isVeg ?? this.isVeg,
      isJainFriendly: isJainFriendly ?? this.isJainFriendly,
      isHealthy: isHealthy ?? this.isHealthy,
      isBudgetFriendly: isBudgetFriendly ?? this.isBudgetFriendly,
      tags: tags ?? this.tags,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    const eq = DeepCollectionEquality();
    return other is Meal &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.itemKey == itemKey &&
        other.vendorId == vendorId &&
        other.vendorName == vendorName &&
        other.vendorLocation == vendorLocation &&
        other.price == price &&
        other.discountedPrice == discountedPrice &&
        other.offerLabel == offerLabel &&
        eq.equals(other.mealTypes, mealTypes) &&
        other.isVeg == isVeg &&
        other.isJainFriendly == isJainFriendly &&
        other.isHealthy == isHealthy &&
        other.isBudgetFriendly == isBudgetFriendly &&
        eq.equals(other.tags, tags) &&
        other.rating == rating &&
        other.ratingCount == ratingCount &&
        other.imageUrl == imageUrl &&
        other.isAvailable == isAvailable &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        itemKey,
        vendorId,
        price,
        discountedPrice,
        const DeepCollectionEquality().hash(mealTypes),
        isVeg,
        isJainFriendly,
        isHealthy,
        isBudgetFriendly,
        rating,
        ratingCount,
        isAvailable,
      );

  @override
  String toString() => 'Meal($id, $name @ $vendorName, ${effectivePrice.toStringAsFixed(0)})';
}
