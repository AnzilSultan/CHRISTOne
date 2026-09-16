import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/meal.dart';

class MealModel extends Meal {
  const MealModel({
    required super.id,
    required super.name,
    required super.description,
    required super.vendorName,
    required super.vendorLocation,
    required super.price,
    super.discountedPrice,
    required super.category,
    required super.tags,
    super.imageUrl,
    required super.rating,
    required super.ratingCount,
    required super.isAvailable,
    required super.createdAt,
    super.cafeteria,
    super.foodPreference,
    super.isHealthy,
  });

  factory MealModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final tagsList = List<String>.from(data['tags'] ?? []);
    return MealModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      vendorName: data['vendorName'] ?? '',
      vendorLocation: data['vendorLocation'] ?? '',
      price: (data['price'] as num? ?? 0).toDouble(),
      discountedPrice: (data['discountedPrice'] as num?)?.toDouble(),
      category: data['category'] ?? 'snack',
      tags: tagsList,
      imageUrl: data['imageUrl'],
      rating: (data['rating'] as num? ?? 0).toDouble(),
      ratingCount: (data['ratingCount'] as num? ?? 0).toInt(),
      isAvailable: data['isAvailable'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      cafeteria: data['cafeteria'] ?? data['vendorLocation'] ?? 'Gourmet Kitchen',
      foodPreference: data['foodPreference'] ?? (tagsList.contains('veg') ? 'veg' : 'nonVeg'),
      isHealthy: data['isHealthy'] ?? tagsList.contains('healthy'),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'vendorName': vendorName,
      'vendorLocation': vendorLocation,
      'price': price,
      'discountedPrice': discountedPrice,
      'category': category,
      'tags': tags,
      'imageUrl': imageUrl,
      'rating': rating,
      'ratingCount': ratingCount,
      'isAvailable': isAvailable,
      'createdAt': Timestamp.fromDate(createdAt),
      'cafeteria': cafeteria,
      'foodPreference': foodPreference,
      'isHealthy': isHealthy,
    };
  }

  factory MealModel.fromEntity(Meal entity) {
    return MealModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      vendorName: entity.vendorName,
      vendorLocation: entity.vendorLocation,
      price: entity.price,
      discountedPrice: entity.discountedPrice,
      category: entity.category,
      tags: entity.tags,
      imageUrl: entity.imageUrl,
      rating: entity.rating,
      ratingCount: entity.ratingCount,
      isAvailable: entity.isAvailable,
      createdAt: entity.createdAt,
      cafeteria: entity.cafeteria,
      foodPreference: entity.foodPreference,
      isHealthy: entity.isHealthy,
    );
  }

  Meal toEntity() {
    return this;
  }
}
