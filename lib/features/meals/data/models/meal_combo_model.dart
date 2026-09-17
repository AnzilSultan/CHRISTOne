import 'package:christone/features/meals/data/models/firestore_readers.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/entities/meal_combo.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MealComboModel extends MealCombo {
  const MealComboModel({
    required super.id,
    required super.name,
    required super.description,
    super.mealType,
    super.mealIds,
    super.mealNames,
    super.vendorIds,
    super.vendorNames,
    required super.comboPrice,
    required super.originalPrice,
    super.isVeg,
    super.isHealthy,
    super.isBudgetFriendly,
    super.tags,
    super.isAvailable,
    super.createdAt,
  });

  /// Throws [FormatException] when the document has no name or combo price.
  factory MealComboModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final name = FirestoreReaders.string(data, 'name').trim();
    final comboPrice = FirestoreReaders.optionalNumber(data, 'comboPrice');
    if (name.isEmpty || comboPrice == null || comboPrice < 0) {
      throw FormatException('combo ${doc.id} is missing a name or valid price');
    }
    return MealComboModel(
      id: doc.id,
      name: name,
      description: FirestoreReaders.string(data, 'description'),
      mealType: MealType.parse(FirestoreReaders.optionalString(data, 'mealType')),
      mealIds: FirestoreReaders.stringList(data, 'mealIds'),
      mealNames: FirestoreReaders.stringList(data, 'mealNames'),
      vendorIds: FirestoreReaders.stringList(data, 'vendorIds'),
      vendorNames: FirestoreReaders.stringList(data, 'vendorNames'),
      comboPrice: comboPrice,
      originalPrice: FirestoreReaders.number(data, 'originalPrice', comboPrice),
      isVeg: FirestoreReaders.boolean(data, 'isVeg', true),
      isHealthy: FirestoreReaders.boolean(data, 'isHealthy'),
      isBudgetFriendly: FirestoreReaders.boolean(data, 'isBudgetFriendly'),
      tags: FirestoreReaders.stringList(data, 'tags'),
      isAvailable: FirestoreReaders.boolean(data, 'isAvailable', true),
      createdAt: FirestoreReaders.date(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'name': name,
        'description': description,
        'mealType': mealType?.name,
        'mealIds': mealIds,
        'mealNames': mealNames,
        'vendorIds': vendorIds,
        'vendorNames': vendorNames,
        'comboPrice': comboPrice,
        'originalPrice': originalPrice,
        'isVeg': isVeg,
        'isHealthy': isHealthy,
        'isBudgetFriendly': isBudgetFriendly,
        'tags': tags,
        'isAvailable': isAvailable,
        if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      };
}
