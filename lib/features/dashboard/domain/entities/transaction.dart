import 'package:flutter/material.dart';

enum TransactionType {
  income,
  expense;

  static TransactionType parse(String? raw) =>
      raw == 'income' ? TransactionType.income : TransactionType.expense;
}

/// Where a transaction came from. Non-manual sources carry a `sourceRefId`
/// that is used to guarantee the same real-world event is never recorded
/// twice (an accepted project's stipend, an event's entry fee).
enum TransactionSource {
  manual,
  projectIncome,
  eventFee;

  static TransactionSource parse(String? raw) => TransactionSource.values.firstWhere(
        (s) => s.name == raw,
        orElse: () => TransactionSource.manual,
      );
}

enum TransactionCategory {
  // Expense categories
  food('Food', Icons.restaurant_rounded, false),
  transport('Transport', Icons.directions_bus_rounded, false),
  academics('Academics', Icons.school_rounded, false),
  shopping('Shopping', Icons.shopping_bag_rounded, false),
  entertainment('Entertainment', Icons.movie_rounded, false),
  health('Health', Icons.favorite_rounded, false),
  bills('Bills', Icons.receipt_long_rounded, false),
  others('Others', Icons.more_horiz_rounded, false),

  // Income categories
  allowance('Allowance', Icons.savings_rounded, true),
  parents('Parents', Icons.family_restroom_rounded, true),
  salary('Salary', Icons.work_rounded, true),
  freelance('Freelance', Icons.laptop_mac_rounded, true),
  inHouseProject('In-House Project', Icons.engineering_rounded, true),
  scholarship('Scholarship', Icons.emoji_events_rounded, true),
  refund('Refund', Icons.undo_rounded, true),
  otherIncome('Other', Icons.add_circle_outline_rounded, true);

  const TransactionCategory(this.displayName, this.icon, this.isIncome);

  final String displayName;
  final IconData icon;
  final bool isIncome;

  bool get isExpense => !isIncome;

  static List<TransactionCategory> get expenseCategories =>
      values.where((c) => c.isExpense).toList(growable: false);

  static List<TransactionCategory> get incomeCategories =>
      values.where((c) => c.isIncome).toList(growable: false);

  static List<TransactionCategory> forType(TransactionType type) =>
      type == TransactionType.income ? incomeCategories : expenseCategories;

  /// Index of this category within its own type's list; used to pick a stable
  /// chart colour from the theme palette.
  int get paletteIndex => forType(isIncome ? TransactionType.income : TransactionType.expense).indexOf(this);

  /// Tolerant parser that also understands the field names written by
  /// earlier versions of the app.
  static TransactionCategory parse(String? raw, TransactionType type) {
    if (raw != null) {
      for (final c in values) {
        if (c.name == raw) return c;
      }
      switch (raw) {
        case 'education':
          return TransactionCategory.academics;
        case 'utilities':
          return TransactionCategory.bills;
        case 'income':
          return TransactionCategory.otherIncome;
        case 'other':
          return type == TransactionType.income
              ? TransactionCategory.otherIncome
              : TransactionCategory.others;
      }
    }
    return type == TransactionType.income
        ? TransactionCategory.otherIncome
        : TransactionCategory.others;
  }
}

/// A single expense or income record stored at users/{uid}/transactions/{id}.
class Transaction {
  final String id;
  final String userId;
  final TransactionType type;
  final double amount;
  final TransactionCategory category;
  final String title;
  final String? notes;
  final DateTime date;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final TransactionSource source;
  final String? sourceRefId;
  final String currency;

  const Transaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.category,
    required this.title,
    this.notes,
    required this.date,
    this.createdAt,
    this.updatedAt,
    this.source = TransactionSource.manual,
    this.sourceRefId,
    this.currency = 'INR',
  });

  bool get isExpense => type == TransactionType.expense;
  bool get isIncome => type == TransactionType.income;

  /// Positive for income, negative for expenses.
  double get signedAmount => isIncome ? amount : -amount;

  Transaction copyWith({
    String? id,
    String? userId,
    TransactionType? type,
    double? amount,
    TransactionCategory? category,
    String? title,
    String? notes,
    DateTime? date,
    DateTime? createdAt,
    DateTime? updatedAt,
    TransactionSource? source,
    String? sourceRefId,
    String? currency,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      source: source ?? this.source,
      sourceRefId: sourceRefId ?? this.sourceRefId,
      currency: currency ?? this.currency,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Transaction &&
          other.id == id &&
          other.userId == userId &&
          other.type == type &&
          other.amount == amount &&
          other.category == category &&
          other.title == title &&
          other.notes == notes &&
          other.date == date &&
          other.source == source &&
          other.sourceRefId == sourceRefId &&
          other.currency == currency;

  @override
  int get hashCode => Object.hash(
        id, userId, type, amount, category, title, notes, date, source, sourceRefId, currency,
      );

  @override
  String toString() => 'Transaction($id, ${type.name}, $amount, ${category.name}, $title)';
}
