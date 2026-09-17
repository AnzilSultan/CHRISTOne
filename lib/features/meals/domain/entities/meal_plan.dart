import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:collection/collection.dart';

/// Days of a Monday-based planner week. [key] is the Firestore field name.
enum PlanDay {
  mon('mon', 'Mon', 'Monday', DateTime.monday),
  tue('tue', 'Tue', 'Tuesday', DateTime.tuesday),
  wed('wed', 'Wed', 'Wednesday', DateTime.wednesday),
  thu('thu', 'Thu', 'Thursday', DateTime.thursday),
  fri('fri', 'Fri', 'Friday', DateTime.friday),
  sat('sat', 'Sat', 'Saturday', DateTime.saturday),
  sun('sun', 'Sun', 'Sunday', DateTime.sunday);

  const PlanDay(this.key, this.shortLabel, this.label, this.weekday);

  final String key;
  final String shortLabel;
  final String label;
  final int weekday;

  static PlanDay forDate(DateTime date) =>
      PlanDay.values.firstWhere((d) => d.weekday == date.weekday);

  static PlanDay? parse(String? key) =>
      PlanDay.values.firstWhereOrNull((d) => d.key == key);

  /// Calendar date of this day inside the week starting at [weekStart].
  DateTime dateIn(DateTime weekStart) => weekStart.add(Duration(days: weekday - DateTime.monday));
}

/// The three planner slots per day. [key] is the Firestore field name.
enum MealSlotType {
  breakfast('breakfast', 'Breakfast', '7:30 – 9:30 AM', MealType.breakfast),
  lunch('lunch', 'Lunch', '12:00 – 2:00 PM', MealType.lunch),
  dinner('dinner', 'Dinner', '7:00 – 9:00 PM', MealType.dinner);

  const MealSlotType(this.key, this.label, this.timeHint, this.mealType);

  final String key;
  final String label;
  final String timeHint;

  /// The catalogue meal type that naturally fills this slot.
  final MealType mealType;

  static MealSlotType? parse(String? key) =>
      MealSlotType.values.firstWhereOrNull((s) => s.key == key);
}

/// Snapshot of a meal placed in a planner slot. Stores the effective price at
/// planning time so the plan total stays stable if the catalogue changes.
class PlannedMeal {
  final String mealId;
  final String name;
  final String vendorName;
  final double price;

  const PlannedMeal({
    required this.mealId,
    required this.name,
    required this.vendorName,
    required this.price,
  });

  factory PlannedMeal.fromMeal(Meal meal) => PlannedMeal(
        mealId: meal.id,
        name: meal.name,
        vendorName: meal.vendorName,
        price: meal.effectivePrice,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlannedMeal &&
          other.mealId == mealId &&
          other.name == name &&
          other.vendorName == vendorName &&
          other.price == price;

  @override
  int get hashCode => Object.hash(mealId, name, vendorName, price);

  @override
  String toString() => 'PlannedMeal($mealId, $name, $price)';
}

/// Breakfast, lunch and dinner for one day.
class MealSlot {
  final PlannedMeal? breakfast;
  final PlannedMeal? lunch;
  final PlannedMeal? dinner;

  const MealSlot({this.breakfast, this.lunch, this.dinner});

  static const MealSlot empty = MealSlot();

  PlannedMeal? operator [](MealSlotType type) {
    switch (type) {
      case MealSlotType.breakfast:
        return breakfast;
      case MealSlotType.lunch:
        return lunch;
      case MealSlotType.dinner:
        return dinner;
    }
  }

  MealSlot withSlot(MealSlotType type, PlannedMeal? meal) {
    switch (type) {
      case MealSlotType.breakfast:
        return MealSlot(breakfast: meal, lunch: lunch, dinner: dinner);
      case MealSlotType.lunch:
        return MealSlot(breakfast: breakfast, lunch: meal, dinner: dinner);
      case MealSlotType.dinner:
        return MealSlot(breakfast: breakfast, lunch: lunch, dinner: meal);
    }
  }

  List<PlannedMeal> get plannedMeals => [breakfast, lunch, dinner].nonNulls.toList(growable: false);

  double get plannedCost => plannedMeals.fold(0.0, (sum, m) => sum + m.price);

  int get filledCount => plannedMeals.length;

  bool get isEmpty => filledCount == 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealSlot &&
          other.breakfast == breakfast &&
          other.lunch == lunch &&
          other.dinner == dinner;

  @override
  int get hashCode => Object.hash(breakfast, lunch, dinner);
}

/// One student's plan for a single Monday-to-Sunday week, stored at
/// `users/{uid}/mealPlans/{weekKey}`.
class MealPlan {
  static const int slotsPerWeek = 21;

  final String weekKey;
  final DateTime weekStart;
  final String userId;
  final Map<String, MealSlot> days;
  final double? weeklyBudget;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MealPlan({
    required this.weekKey,
    required this.weekStart,
    required this.userId,
    required this.days,
    this.weeklyBudget,
    this.createdAt,
    this.updatedAt,
  });

  /// A plan with all 21 slots empty for the week containing [date].
  factory MealPlan.empty({required String userId, required DateTime date, double? weeklyBudget}) {
    return MealPlan(
      weekKey: weekKeyFor(date),
      weekStart: weekStartFor(date),
      userId: userId,
      days: const {},
      weeklyBudget: weeklyBudget,
    );
  }

  /// Monday 00:00 of the week containing [date]; identical to the dashboard's
  /// week boundaries so planned and actual spend line up.
  static DateTime weekStartFor(DateTime date) => FinancialCalculator.startOfWeek(date);

  /// `yyyy-MM-dd` of the week's Monday; the Firestore document id.
  static String weekKeyFor(DateTime date) {
    final start = weekStartFor(date);
    final m = start.month.toString().padLeft(2, '0');
    final d = start.day.toString().padLeft(2, '0');
    return '${start.year}-$m-$d';
  }

  /// Parses a `yyyy-MM-dd` week key back to its Monday, or null if malformed.
  static DateTime? parseWeekKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    final date = DateTime(y, m, d);
    return date.weekday == DateTime.monday ? date : null;
  }

  DateTime get weekEnd => weekStart.add(const Duration(days: 6));

  MealSlot daySlot(PlanDay day) => days[day.key] ?? MealSlot.empty;

  PlannedMeal? slotFor(PlanDay day, MealSlotType type) => daySlot(day)[type];

  /// Slots for the calendar day [now], or null when [now] is outside this week.
  MealSlot? slotsOn(DateTime now) {
    final day = FinancialCalculator.startOfDay(now);
    if (day.isBefore(weekStart) || !day.isBefore(weekStart.add(const Duration(days: 7)))) {
      return null;
    }
    return daySlot(PlanDay.forDate(day));
  }

  double get plannedCost => PlanDay.values.fold(0.0, (sum, d) => sum + daySlot(d).plannedCost);

  int get slotsFilled => PlanDay.values.fold(0, (sum, d) => sum + daySlot(d).filledCount);

  bool get isEmpty => slotsFilled == 0;

  bool get hasWeeklyBudget => (weeklyBudget ?? 0) > 0;

  double? get remainingBudget => hasWeeklyBudget ? weeklyBudget! - plannedCost : null;

  bool get isOverBudget => hasWeeklyBudget && plannedCost > weeklyBudget!;

  MealPlan withSlot(PlanDay day, MealSlotType type, PlannedMeal? meal) {
    final updated = Map<String, MealSlot>.from(days);
    updated[day.key] = daySlot(day).withSlot(type, meal);
    return copyWith(days: updated);
  }

  MealPlan copyWith({
    String? weekKey,
    DateTime? weekStart,
    String? userId,
    Map<String, MealSlot>? days,
    double? weeklyBudget,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MealPlan(
      weekKey: weekKey ?? this.weekKey,
      weekStart: weekStart ?? this.weekStart,
      userId: userId ?? this.userId,
      days: days ?? this.days,
      weeklyBudget: weeklyBudget ?? this.weeklyBudget,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Equality on the planned content only (ids, timestamps aside), used to
  /// detect unsaved changes in the planner.
  bool hasSameSlotsAs(MealPlan other) =>
      PlanDay.values.every((d) => daySlot(d) == other.daySlot(d));

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealPlan &&
          other.weekKey == weekKey &&
          other.weekStart == weekStart &&
          other.userId == userId &&
          hasSameSlotsAs(other) &&
          other.weeklyBudget == weeklyBudget &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
        weekKey,
        userId,
        weeklyBudget,
        Object.hashAll(PlanDay.values.map(daySlot)),
      );

  @override
  String toString() => 'MealPlan($weekKey, $slotsFilled slots, cost $plannedCost)';
}
