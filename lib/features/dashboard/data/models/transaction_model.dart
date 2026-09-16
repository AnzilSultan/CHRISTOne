import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;

class TransactionModel extends Transaction {
  const TransactionModel({
    required super.id,
    required super.userId,
    required super.type,
    required super.amount,
    required super.category,
    required super.title,
    super.notes,
    required super.date,
    super.createdAt,
    super.updatedAt,
    super.source,
    super.sourceRefId,
    super.currency,
  });

  /// Document id for transactions generated from another record, so the same
  /// stipend or fee can never be recorded twice.
  static String deterministicId(TransactionSource source, String refId) =>
      '${source.name}_$refId';

  static DateTime? _date(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  /// Throws [FormatException] for documents that cannot be interpreted as a
  /// transaction (missing/invalid amount or date); callers skip and log those
  /// instead of corrupting totals with guessed values.
  factory TransactionModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawAmount = data['amount'];
    final date = _date(data['date']);
    if (rawAmount is! num || rawAmount.isNaN || rawAmount < 0 || date == null) {
      throw FormatException('Malformed transaction ${doc.id}');
    }
    final type = TransactionType.parse(data['type'] as String?);
    final notes = data['notes'] ?? data['note'];
    return TransactionModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      type: type,
      amount: rawAmount.toDouble(),
      category: TransactionCategory.parse(data['category'] as String?, type),
      title: (data['title'] as String?)?.trim().isNotEmpty == true
          ? (data['title'] as String).trim()
          : TransactionCategory.parse(data['category'] as String?, type).displayName,
      notes: notes is String && notes.trim().isNotEmpty ? notes.trim() : null,
      date: date,
      createdAt: _date(data['createdAt']),
      updatedAt: _date(data['updatedAt']),
      source: TransactionSource.parse(data['source'] as String?),
      sourceRefId: data['sourceRefId'] as String?,
      currency: data['currency'] as String? ?? AppConstants.currencyCode,
    );
  }

  factory TransactionModel.fromEntity(Transaction tx) {
    return TransactionModel(
      id: tx.id,
      userId: tx.userId,
      type: tx.type,
      amount: tx.amount,
      category: tx.category,
      title: tx.title,
      notes: tx.notes,
      date: tx.date,
      createdAt: tx.createdAt,
      updatedAt: tx.updatedAt,
      source: tx.source,
      sourceRefId: tx.sourceRefId,
      currency: tx.currency,
    );
  }

  /// Map for a create or full update. Timestamps are server-assigned.
  Map<String, dynamic> toFirestore({required bool isCreate}) {
    return {
      'id': id,
      'userId': userId,
      'type': type.name,
      'amount': amount,
      'category': category.name,
      'title': title,
      'notes': notes,
      'date': Timestamp.fromDate(date),
      'source': source.name,
      'sourceRefId': sourceRefId,
      'currency': currency,
      'updatedAt': FieldValue.serverTimestamp(),
      if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
