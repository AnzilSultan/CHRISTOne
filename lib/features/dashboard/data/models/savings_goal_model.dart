import 'package:christone/features/dashboard/domain/entities/savings_goal.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SavingsGoalModel extends SavingsGoal {
  const SavingsGoalModel({
    required super.id,
    required super.userId,
    required super.title,
    super.description,
    required super.targetAmount,
    required super.currentAmount,
    super.targetDate,
    required super.createdAt,
  });

  factory SavingsGoalModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final createdAt = data['createdAt'];
    final targetDate = data['targetDate'];
    return SavingsGoalModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      description: data['description'] as String?,
      targetAmount: (data['targetAmount'] as num? ?? 0).toDouble(),
      currentAmount: (data['currentAmount'] as num? ?? 0).toDouble(),
      targetDate: targetDate is Timestamp ? targetDate.toDate() : null,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
    );
  }

  factory SavingsGoalModel.fromEntity(SavingsGoal goal) {
    return SavingsGoalModel(
      id: goal.id,
      userId: goal.userId,
      title: goal.title,
      description: goal.description,
      targetAmount: goal.targetAmount,
      currentAmount: goal.currentAmount,
      targetDate: goal.targetDate,
      createdAt: goal.createdAt,
    );
  }

  Map<String, dynamic> toFirestore({required bool isCreate}) {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'targetDate': targetDate != null ? Timestamp.fromDate(targetDate!) : null,
      'updatedAt': FieldValue.serverTimestamp(),
      if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
