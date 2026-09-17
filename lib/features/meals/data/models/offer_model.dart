import 'package:christone/features/meals/data/models/firestore_readers.dart';
import 'package:christone/features/meals/domain/entities/offer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OfferModel extends Offer {
  const OfferModel({
    required super.id,
    required super.title,
    required super.description,
    required super.vendorId,
    required super.vendorName,
    super.mealId,
    super.comboId,
    super.discountPercent,
    required super.validFrom,
    required super.validUntil,
    super.isActive,
    super.createdAt,
  });

  /// Throws [FormatException] when the title or validity window is missing:
  /// an offer without dates cannot be shown honestly.
  factory OfferModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final title = FirestoreReaders.string(data, 'title').trim();
    final validFrom = FirestoreReaders.date(data['validFrom']);
    final validUntil = FirestoreReaders.date(data['validUntil']);
    if (title.isEmpty || validFrom == null || validUntil == null) {
      throw FormatException('offer ${doc.id} is missing a title or validity dates');
    }
    return OfferModel(
      id: doc.id,
      title: title,
      description: FirestoreReaders.string(data, 'description'),
      vendorId: FirestoreReaders.string(data, 'vendorId'),
      vendorName: FirestoreReaders.string(data, 'vendorName'),
      mealId: FirestoreReaders.optionalString(data, 'mealId'),
      comboId: FirestoreReaders.optionalString(data, 'comboId'),
      discountPercent: FirestoreReaders.optionalNumber(data, 'discountPercent'),
      validFrom: validFrom,
      validUntil: validUntil,
      isActive: FirestoreReaders.boolean(data, 'isActive', true),
      createdAt: FirestoreReaders.date(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'title': title,
        'description': description,
        'vendorId': vendorId,
        'vendorName': vendorName,
        'mealId': mealId,
        'comboId': comboId,
        'discountPercent': discountPercent,
        'validFrom': Timestamp.fromDate(validFrom),
        'validUntil': Timestamp.fromDate(validUntil),
        'isActive': isActive,
        if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      };
}
