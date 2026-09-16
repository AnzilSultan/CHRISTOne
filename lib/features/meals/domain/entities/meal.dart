import 'package:collection/collection.dart';

enum MealCategory { breakfast, lunch, dinner, snack, beverage }

class Meal {
  final String id;
  final String name;
  final String description;
  final String vendorName;
  final String vendorLocation;
  final double price;
  final double? discountedPrice;
  final String category;
  final List<String> tags;
  final String? imageUrl;
  final double rating;
  final int ratingCount;
  final bool isAvailable;
  final String cafeteria;
  final String foodPreference; // 'veg' or 'nonVeg'
  final bool isHealthy;
  final DateTime createdAt;

  const Meal({
    required this.id,
    required this.name,
    required this.description,
    required this.vendorName,
    required this.vendorLocation,
    required this.price,
    this.discountedPrice,
    required this.category,
    required this.tags,
    this.imageUrl,
    required this.rating,
    this.ratingCount = 0,
    this.isAvailable = true,
    required this.createdAt,
    this.cafeteria = 'Gourmet Kitchen',
    this.foodPreference = 'veg',
    this.isHealthy = false,
  });

  bool get isVeg => foodPreference.toLowerCase() == 'veg' || tags.contains('veg');
  bool get isHealthyOption => isHealthy || tags.contains('healthy');
  double get effectivePrice => discountedPrice ?? price;

  Meal copyWith({
    String? id,
    String? name,
    String? description,
    String? vendorName,
    String? vendorLocation,
    double? price,
    double? discountedPrice,
    String? category,
    List<String>? tags,
    String? imageUrl,
    double? rating,
    int? ratingCount,
    bool? isAvailable,
    String? cafeteria,
    String? foodPreference,
    bool? isHealthy,
    DateTime? createdAt,
  }) {
    return Meal(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      vendorName: vendorName ?? this.vendorName,
      vendorLocation: vendorLocation ?? this.vendorLocation,
      price: price ?? this.price,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      isAvailable: isAvailable ?? this.isAvailable,
      cafeteria: cafeteria ?? this.cafeteria,
      foodPreference: foodPreference ?? this.foodPreference,
      isHealthy: isHealthy ?? this.isHealthy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    final listEquals = const DeepCollectionEquality().equals;

    return other is Meal &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.vendorName == vendorName &&
        other.vendorLocation == vendorLocation &&
        other.price == price &&
        other.discountedPrice == discountedPrice &&
        other.category == category &&
        listEquals(other.tags, tags) &&
        other.imageUrl == imageUrl &&
        other.rating == rating &&
        other.ratingCount == ratingCount &&
        other.isAvailable == isAvailable &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        description.hashCode ^
        vendorName.hashCode ^
        vendorLocation.hashCode ^
        price.hashCode ^
        discountedPrice.hashCode ^
        category.hashCode ^
        const DeepCollectionEquality().hash(tags) ^
        imageUrl.hashCode ^
        rating.hashCode ^
        ratingCount.hashCode ^
        isAvailable.hashCode ^
        createdAt.hashCode;
  }
}
