import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Get a document
  Future<Map<String, dynamic>?> getDocument(String path) async {
    final doc = await _firestore.doc(path).get();
    return doc.data();
  }

  // Set a document (create or overwrite)
  Future<void> setDocument(String path, Map<String, dynamic> data) async {
    await _firestore.doc(path).set(data);
  }

  // Update a document
  Future<void> updateDocument(String path, Map<String, dynamic> data) async {
    await _firestore.doc(path).update(data);
  }

  // Delete a document
  Future<void> deleteDocument(String path) async {
    await _firestore.doc(path).delete();
  }

  // Add to collection (auto ID)
  Future<String> addDocument(String collectionPath, Map<String, dynamic> data) async {
    final doc = await _firestore.collection(collectionPath).add(data);
    return doc.id;
  }

  // Get collection
  Future<List<Map<String, dynamic>>> getCollection(
    String path, {
    List<QueryFilter>? filters,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    Query<Map<String, dynamic>> query = _firestore.collection(path);

    if (filters != null) {
      for (final filter in filters) {
        query = query.where(
          filter.field,
          isEqualTo: filter.isEqualTo,
          isGreaterThan: filter.isGreaterThan,
          isLessThan: filter.isLessThan,
          arrayContains: filter.arrayContains,
        );
      }
    }

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
  }

  // Stream a document
  Stream<Map<String, dynamic>?> streamDocument(String path) {
    return _firestore.doc(path).snapshots().map((doc) => doc.data());
  }

  // Stream a collection
  Stream<List<Map<String, dynamic>>> streamCollection(
    String path, {
    List<QueryFilter>? filters,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) {
    Query<Map<String, dynamic>> query = _firestore.collection(path);

    if (filters != null) {
      for (final filter in filters) {
        query = query.where(
          filter.field,
          isEqualTo: filter.isEqualTo,
          isGreaterThan: filter.isGreaterThan,
          isLessThan: filter.isLessThan,
          arrayContains: filter.arrayContains,
        );
      }
    }

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  // Batch write
  Future<void> batchWrite(List<BatchOperation> operations) async {
    final batch = _firestore.batch();
    for (final op in operations) {
      switch (op.type) {
        case BatchType.set:
          batch.set(_firestore.doc(op.path), op.data!);
        case BatchType.update:
          batch.update(_firestore.doc(op.path), op.data!);
        case BatchType.delete:
          batch.delete(_firestore.doc(op.path));
      }
    }
    await batch.commit();
  }
}

class QueryFilter {
  final String field;
  final Object? isEqualTo;
  final Object? isGreaterThan;
  final Object? isLessThan;
  final Object? arrayContains;

  const QueryFilter({
    required this.field,
    this.isEqualTo,
    this.isGreaterThan,
    this.isLessThan,
    this.arrayContains,
  });
}

enum BatchType { set, update, delete }

class BatchOperation {
  final BatchType type;
  final String path;
  final Map<String, dynamic>? data;

  const BatchOperation({
    required this.type,
    required this.path,
    this.data,
  });
}
