import 'package:collection/collection.dart';

class MealPlan {
  final String id;
  final String userId;
  final DateTime weekStartDate;
  final Map<String, List<String>> dailyMeals;
  final double weeklyBudget;
  final double estimatedCost;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MealPlan({
    required this.id,
    required this.userId,
    required this.weekStartDate,
    required this.dailyMeals,
    required this.weeklyBudget,
    required this.estimatedCost,
    required this.createdAt,
    required this.updatedAt,
  });

  MealPlan copyWith({
    String? id,
    String? userId,
    DateTime? weekStartDate,
    Map<String, List<String>>? dailyMeals,
    double? weeklyBudget,
    double? estimatedCost,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MealPlan(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      weekStartDate: weekStartDate ?? this.weekStartDate,
      dailyMeals: dailyMeals ?? this.dailyMeals,
      weeklyBudget: weeklyBudget ?? this.weeklyBudget,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    final mapEquals = const DeepCollectionEquality().equals;

    return other is MealPlan &&
        other.id == id &&
        other.userId == userId &&
        other.weekStartDate == weekStartDate &&
        mapEquals(other.dailyMeals, dailyMeals) &&
        other.weeklyBudget == weeklyBudget &&
        other.estimatedCost == estimatedCost &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        weekStartDate.hashCode ^
        const DeepCollectionEquality().hash(dailyMeals) ^
        weeklyBudget.hashCode ^
        estimatedCost.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }
}
