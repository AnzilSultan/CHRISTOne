import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/budget.dart';

class BudgetModel extends Budget {
  const BudgetModel({
    required super.id,
    required super.userId,
    required super.totalBudget,
    required super.categoryBudgets,
    required super.monthYear,
    required super.createdAt,
  });

  factory BudgetModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BudgetModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      totalBudget: (data['totalBudget'] as num? ?? 0).toDouble(),
      categoryBudgets: Map<String, double>.from(
        (data['categoryBudgets'] as Map<String, dynamic>?)?.map(
              (key, value) => MapEntry(key, (value as num? ?? 0).toDouble()),
            ) ??
            {},
      ),
      monthYear: data['monthYear'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'totalBudget': totalBudget,
      'categoryBudgets': categoryBudgets,
      'monthYear': monthYear,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
