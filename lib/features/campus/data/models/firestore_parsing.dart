import 'package:cloud_firestore/cloud_firestore.dart';

/// Null-safe readers for the loosely typed maps Firestore hands back. Every
/// reader returns a sensible default instead of throwing so one odd field
/// never takes a whole list down; models decide which fields are essential.
abstract final class FirestoreParsing {
  static DateTime? date(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static Timestamp? timestamp(DateTime? value) =>
      value == null ? null : Timestamp.fromDate(value);

  static String string(dynamic value, [String fallback = '']) =>
      value is String ? value.trim() : fallback;

  static String? optionalString(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static int integer(dynamic value, [int fallback = 0]) {
    if (value is int) return value;
    if (value is num && !value.isNaN) return value.toInt();
    return fallback;
  }

  static int? optionalInteger(dynamic value) {
    if (value is int) return value;
    if (value is num && !value.isNaN) return value.toInt();
    return null;
  }

  static double decimal(dynamic value, [double fallback = 0]) {
    if (value is num && !value.isNaN) return value.toDouble();
    return fallback;
  }

  static bool boolean(dynamic value, [bool fallback = false]) =>
      value is bool ? value : fallback;

  static List<String> stringList(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<String>()
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }

  static Map<String, dynamic>? map(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.map((k, v) => MapEntry(k.toString(), v));
    return null;
  }
}
