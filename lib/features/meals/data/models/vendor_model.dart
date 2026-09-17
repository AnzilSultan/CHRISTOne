import 'package:christone/features/meals/data/models/firestore_readers.dart';
import 'package:christone/features/meals/domain/entities/vendor.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VendorModel extends Vendor {
  const VendorModel({
    required super.id,
    required super.name,
    required super.location,
    required super.campus,
    super.description,
    super.openHours,
    super.isOpen,
    super.tags,
    super.rating,
    super.imageUrl,
    super.createdAt,
  });

  /// Throws [FormatException] when the document has no usable name.
  factory VendorModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final name = FirestoreReaders.string(data, 'name').trim();
    if (name.isEmpty) throw FormatException('vendor ${doc.id} has no name');
    return VendorModel(
      id: doc.id,
      name: name,
      location: FirestoreReaders.string(data, 'location'),
      campus: FirestoreReaders.string(data, 'campus'),
      description: FirestoreReaders.string(data, 'description'),
      openHours: FirestoreReaders.string(data, 'openHours'),
      isOpen: FirestoreReaders.boolean(data, 'isOpen', true),
      tags: FirestoreReaders.stringList(data, 'tags'),
      rating: FirestoreReaders.number(data, 'rating'),
      imageUrl: FirestoreReaders.optionalString(data, 'imageUrl'),
      createdAt: FirestoreReaders.date(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'name': name,
        'location': location,
        'campus': campus,
        'description': description,
        'openHours': openHours,
        'isOpen': isOpen,
        'tags': tags,
        'rating': rating,
        'imageUrl': imageUrl,
        if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      };
}
