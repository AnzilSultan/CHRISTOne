import 'package:christone/features/meals/data/models/firestore_readers.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MealPlanModel extends MealPlan {
  const MealPlanModel({
    required super.weekKey,
    required super.weekStart,
    required super.userId,
    required super.days,
    super.weeklyBudget,
    super.createdAt,
    super.updatedAt,
  });

  factory MealPlanModel.fromEntity(MealPlan plan) => MealPlanModel(
        weekKey: plan.weekKey,
        weekStart: plan.weekStart,
        userId: plan.userId,
        days: plan.days,
        weeklyBudget: plan.weeklyBudget,
        createdAt: plan.createdAt,
        updatedAt: plan.updatedAt,
      );

  /// Tolerant of missing days/slots; a slot with no meal id is treated as
  /// empty rather than failing the whole plan.
  factory MealPlanModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      MealPlanModel.fromMap(doc.id, doc.data() ?? const <String, dynamic>{});

  factory MealPlanModel.fromMap(String docId, Map<String, dynamic> data) {
    final weekKey = FirestoreReaders.string(data, 'weekKey', docId);
    final weekStart = FirestoreReaders.date(data['weekStart']) ??
        MealPlan.parseWeekKey(weekKey) ??
        MealPlan.weekStartFor(DateTime.now());
    final rawDays = FirestoreReaders.map(data['days']) ?? const <String, dynamic>{};
    final days = <String, MealSlot>{};
    for (final day in PlanDay.values) {
      final rawSlots = FirestoreReaders.map(rawDays[day.key]);
      if (rawSlots == null) continue;
      days[day.key] = MealSlot(
        breakfast: _plannedMeal(rawSlots[MealSlotType.breakfast.key]),
        lunch: _plannedMeal(rawSlots[MealSlotType.lunch.key]),
        dinner: _plannedMeal(rawSlots[MealSlotType.dinner.key]),
      );
    }
    final budget = FirestoreReaders.optionalNumber(data, 'weeklyBudget');
    return MealPlanModel(
      weekKey: weekKey,
      weekStart: weekStart,
      userId: FirestoreReaders.string(data, 'userId'),
      days: days,
      weeklyBudget: budget != null && budget > 0 ? budget : null,
      createdAt: FirestoreReaders.date(data['createdAt']),
      updatedAt: FirestoreReaders.date(data['updatedAt']),
    );
  }

  static PlannedMeal? _plannedMeal(dynamic raw) {
    final map = FirestoreReaders.map(raw);
    if (map == null) return null;
    final mealId = FirestoreReaders.string(map, 'mealId').trim();
    if (mealId.isEmpty) return null;
    return PlannedMeal(
      mealId: mealId,
      name: FirestoreReaders.string(map, 'name'),
      vendorName: FirestoreReaders.string(map, 'vendorName'),
      price: FirestoreReaders.number(map, 'price'),
    );
  }

  static Map<String, dynamic>? _slotMap(PlannedMeal? meal) => meal == null
      ? null
      : {
          'mealId': meal.mealId,
          'name': meal.name,
          'vendorName': meal.vendorName,
          'price': meal.price,
        };

  /// Every one of the 21 slot keys is written (null when empty) so a merge
  /// write clears slots the student removed.
  Map<String, dynamic> daysToFirestore() => {
        for (final day in PlanDay.values)
          day.key: {
            for (final slot in MealSlotType.values) slot.key: _slotMap(daySlot(day)[slot]),
          },
      };

  /// Fields for a merge write. Timestamps are server generated; [isCreate]
  /// adds `createdAt` only for a brand-new document so it is never reset.
  Map<String, dynamic> toFirestore({required bool isCreate}) => {
        'weekKey': weekKey,
        'weekStart': Timestamp.fromDate(weekStart),
        'userId': userId,
        'days': daysToFirestore(),
        'weeklyBudget': weeklyBudget,
        'plannedCost': plannedCost,
        'updatedAt': FieldValue.serverTimestamp(),
        if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
      };

  /// Plain-Dart view of the document (no Firestore sentinels) for tests and
  /// round-tripping through [fromMap].
  Map<String, dynamic> toMap() => {
        'weekKey': weekKey,
        'weekStart': weekStart,
        'userId': userId,
        'days': daysToFirestore(),
        'weeklyBudget': weeklyBudget,
        'plannedCost': plannedCost,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}
