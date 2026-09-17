import 'package:christone/features/meals/data/models/firestore_readers.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MealModel extends Meal {
  const MealModel({
    required super.id,
    required super.name,
    required super.description,
    required super.itemKey,
    required super.vendorId,
    required super.vendorName,
    required super.vendorLocation,
    required super.price,
    super.discountedPrice,
    super.offerLabel,
    super.mealTypes,
    super.isVeg,
    super.isJainFriendly,
    super.isHealthy,
    super.isBudgetFriendly,
    super.tags,
    super.rating,
    super.ratingCount,
    super.imageUrl,
    super.isAvailable,
    super.createdAt,
  });

  /// Throws [FormatException] when the document has no name or a negative /
  /// missing price; callers skip and log such documents.
  factory MealModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final name = FirestoreReaders.string(data, 'name').trim();
    final price = FirestoreReaders.optionalNumber(data, 'price');
    if (name.isEmpty || price == null || price < 0) {
      throw FormatException('meal ${doc.id} is missing a name or valid price');
    }
    final discounted = FirestoreReaders.optionalNumber(data, 'discountedPrice');
    return MealModel(
      id: doc.id,
      name: name,
      description: FirestoreReaders.string(data, 'description'),
      itemKey: FirestoreReaders.string(data, 'itemKey'),
      vendorId: FirestoreReaders.string(data, 'vendorId'),
      vendorName: FirestoreReaders.string(data, 'vendorName'),
      vendorLocation: FirestoreReaders.string(data, 'vendorLocation'),
      price: price,
      discountedPrice: discounted != null && discounted >= 0 ? discounted : null,
      offerLabel: FirestoreReaders.optionalString(data, 'offerLabel'),
      mealTypes: MealType.parseList(data['mealTypes']),
      isVeg: FirestoreReaders.boolean(data, 'isVeg', true),
      isJainFriendly: FirestoreReaders.boolean(data, 'isJainFriendly'),
      isHealthy: FirestoreReaders.boolean(data, 'isHealthy'),
      isBudgetFriendly: FirestoreReaders.boolean(data, 'isBudgetFriendly'),
      tags: FirestoreReaders.stringList(data, 'tags'),
      rating: FirestoreReaders.number(data, 'rating'),
      ratingCount: FirestoreReaders.integer(data, 'ratingCount'),
      imageUrl: FirestoreReaders.optionalString(data, 'imageUrl'),
      isAvailable: FirestoreReaders.boolean(data, 'isAvailable', true),
      createdAt: FirestoreReaders.date(data['createdAt']),
    );
  }

  factory MealModel.fromEntity(Meal meal) => MealModel(
        id: meal.id,
        name: meal.name,
        description: meal.description,
        itemKey: meal.itemKey,
        vendorId: meal.vendorId,
        vendorName: meal.vendorName,
        vendorLocation: meal.vendorLocation,
        price: meal.price,
        discountedPrice: meal.discountedPrice,
        offerLabel: meal.offerLabel,
        mealTypes: meal.mealTypes,
        isVeg: meal.isVeg,
        isJainFriendly: meal.isJainFriendly,
        isHealthy: meal.isHealthy,
        isBudgetFriendly: meal.isBudgetFriendly,
        tags: meal.tags,
        rating: meal.rating,
        ratingCount: meal.ratingCount,
        imageUrl: meal.imageUrl,
        isAvailable: meal.isAvailable,
        createdAt: meal.createdAt,
      );

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'name': name,
        'description': description,
        'itemKey': itemKey,
        'vendorId': vendorId,
        'vendorName': vendorName,
        'vendorLocation': vendorLocation,
        'price': price,
        'discountedPrice': discountedPrice,
        'offerLabel': offerLabel,
        'mealTypes': mealTypes.map((t) => t.name).toList(),
        'isVeg': isVeg,
        'isJainFriendly': isJainFriendly,
        'isHealthy': isHealthy,
        'isBudgetFriendly': isBudgetFriendly,
        'tags': tags,
        'rating': rating,
        'ratingCount': ratingCount,
        'imageUrl': imageUrl,
        'isAvailable': isAvailable,
        if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      };
}
