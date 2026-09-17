import 'package:cloud_firestore/cloud_firestore.dart';

/// Null-safe readers for loosely typed Firestore maps. Seeded documents are
/// well formed, but a hand-edited or partially migrated document must never
/// take the whole stream down.
abstract final class FirestoreReaders {
  static String string(Map<String, dynamic> data, String key, [String fallback = '']) {
    final value = data[key];
    return value is String ? value : fallback;
  }

  static String? optionalString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is! String) return null;
    return value.trim().isEmpty ? null : value;
  }

  static double number(Map<String, dynamic> data, String key, [double fallback = 0]) {
    final value = data[key];
    if (value is num && !value.isNaN) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  static double? optionalNumber(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is num && !value.isNaN) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int integer(Map<String, dynamic> data, String key, [int fallback = 0]) {
    final value = data[key];
    if (value is num && !value.isNaN) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static bool boolean(Map<String, dynamic> data, String key, [bool fallback = false]) {
    final value = data[key];
    return value is bool ? value : fallback;
  }

  static List<String> stringList(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is! List) return const [];
    return value.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList(growable: false);
  }

  static DateTime? date(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  static Map<String, dynamic>? map(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.map((k, v) => MapEntry(k.toString(), v));
    return null;
  }
}
