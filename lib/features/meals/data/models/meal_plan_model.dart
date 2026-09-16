import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/meal_plan.dart';

class MealPlanModel extends MealPlan {
  const MealPlanModel({
    required super.id,
    required super.userId,
    required super.weekStartDate,
    required super.dailyMeals,
    required super.weeklyBudget,
    required super.estimatedCost,
    required super.createdAt,
    required super.updatedAt,
  });

  factory MealPlanModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final rawDailyMeals = data['dailyMeals'] as Map<String, dynamic>? ?? {};
    final dailyMeals = rawDailyMeals.map((key, value) =>
        MapEntry(key, value is List ? List<String>.from(value) : <String>[]));

    return MealPlanModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      weekStartDate: (data['weekStartDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      dailyMeals: dailyMeals,
      weeklyBudget: (data['weeklyBudget'] as num? ?? 0).toDouble(),
      estimatedCost: (data['estimatedCost'] as num? ?? 0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'weekStartDate': Timestamp.fromDate(weekStartDate),
      'dailyMeals': dailyMeals,
      'weeklyBudget': weeklyBudget,
      'estimatedCost': estimatedCost,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory MealPlanModel.fromEntity(MealPlan entity) {
    return MealPlanModel(
      id: entity.id,
      userId: entity.userId,
      weekStartDate: entity.weekStartDate,
      dailyMeals: entity.dailyMeals,
      weeklyBudget: entity.weeklyBudget,
      estimatedCost: entity.estimatedCost,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  MealPlan toEntity() {
    return this;
  }
}
