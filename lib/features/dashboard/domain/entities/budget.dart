class Budget {
  final String id;
  final String userId;
  final double totalBudget;
  final Map<String, double> categoryBudgets;
  final String monthYear;
  final DateTime createdAt;

  const Budget({
    required this.id,
    required this.userId,
    required this.totalBudget,
    required this.categoryBudgets,
    required this.monthYear,
    required this.createdAt,
  });

  double get totalAllocated => categoryBudgets.values.fold(0, (a, b) => a + b);
  double get unallocated => totalBudget - totalAllocated;

  Budget copyWith({
    String? id,
    String? userId,
    double? totalBudget,
    Map<String, double>? categoryBudgets,
    String? monthYear,
    DateTime? createdAt,
  }) {
    return Budget(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      totalBudget: totalBudget ?? this.totalBudget,
      categoryBudgets: categoryBudgets ?? this.categoryBudgets,
      monthYear: monthYear ?? this.monthYear,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
