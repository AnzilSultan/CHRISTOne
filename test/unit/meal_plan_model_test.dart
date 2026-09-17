import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/features/meals/data/models/meal_plan_model.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

const dosa = PlannedMeal(mealId: 'meal_dosa', name: 'Masala Dosa', vendorName: 'South Express', price: 50);
const thali = PlannedMeal(mealId: 'meal_thali', name: 'Veg Thali', vendorName: 'Central Canteen', price: 80);
const biryani = PlannedMeal(mealId: 'meal_biryani', name: 'Chicken Biryani', vendorName: 'North Square', price: 140);

void main() {
  group('week boundaries', () {
    // 2026-09-14 is a Monday.
    final monday = DateTime(2026, 9, 14);

    test('a mid-week date maps to the Monday of that week', () {
      final wednesday = DateTime(2026, 9, 16, 15, 30);
      expect(wednesday.weekday, DateTime.wednesday);
      expect(MealPlan.weekStartFor(wednesday), monday);
      expect(MealPlan.weekKeyFor(wednesday), '2026-09-14');
    });

    test('Sunday belongs to the week that started the previous Monday', () {
      final sunday = DateTime(2026, 9, 20, 23, 59);
      expect(sunday.weekday, DateTime.sunday);
      expect(MealPlan.weekStartFor(sunday), monday);
      expect(MealPlan.weekKeyFor(sunday), '2026-09-14');
    });

    test('Monday maps to itself at midnight', () {
      expect(MealPlan.weekStartFor(DateTime(2026, 9, 14, 9)), monday);
      expect(MealPlan.weekKeyFor(monday), '2026-09-14');
    });

    test('matches the dashboard week boundaries exactly', () {
      for (var i = 0; i < 14; i++) {
        final date = DateTime(2026, 9, 10 + i, 12);
        expect(MealPlan.weekStartFor(date), FinancialCalculator.startOfWeek(date));
        expect(MealPlan.weekStartFor(date), FinancialCalculator.weekRange(date).start);
      }
    });

    test('week keys are zero padded and cross month and year boundaries', () {
      expect(MealPlan.weekKeyFor(DateTime(2026, 1, 8)), '2026-01-05');
      expect(MealPlan.weekKeyFor(DateTime(2026, 1, 1)), '2025-12-29');
    });

    test('parseWeekKey round-trips and rejects non-Monday or malformed keys', () {
      expect(MealPlan.parseWeekKey('2026-09-14'), monday);
      expect(MealPlan.parseWeekKey('2026-09-16'), isNull);
      expect(MealPlan.parseWeekKey('2026/09/14'), isNull);
      expect(MealPlan.parseWeekKey('nope'), isNull);
    });

    test('PlanDay resolves the calendar date within a week', () {
      expect(PlanDay.forDate(DateTime(2026, 9, 20)), PlanDay.sun);
      expect(PlanDay.sun.dateIn(monday), DateTime(2026, 9, 20));
      expect(PlanDay.mon.dateIn(monday), monday);
      expect(PlanDay.parse('thu'), PlanDay.thu);
      expect(PlanDay.parse('xyz'), isNull);
    });
  });

  group('plan arithmetic', () {
    final base = MealPlan.empty(userId: 'u1', date: DateTime(2026, 9, 16), weeklyBudget: 1050);

    test('an empty plan has no cost and no filled slots', () {
      expect(base.plannedCost, 0);
      expect(base.slotsFilled, 0);
      expect(base.isEmpty, isTrue);
      expect(base.weekKey, '2026-09-14');
      expect(base.remainingBudget, 1050);
    });

    test('plannedCost sums every filled slot and withSlot(null) clears it', () {
      final plan = base
          .withSlot(PlanDay.mon, MealSlotType.breakfast, dosa)
          .withSlot(PlanDay.mon, MealSlotType.lunch, thali)
          .withSlot(PlanDay.fri, MealSlotType.dinner, biryani);
      expect(plan.plannedCost, 270);
      expect(plan.slotsFilled, 3);
      expect(plan.daySlot(PlanDay.mon).plannedCost, 130);
      expect(plan.slotFor(PlanDay.fri, MealSlotType.dinner), biryani);

      final cleared = plan.withSlot(PlanDay.fri, MealSlotType.dinner, null);
      expect(cleared.plannedCost, 130);
      expect(cleared.slotsFilled, 2);
      expect(cleared.slotFor(PlanDay.fri, MealSlotType.dinner), isNull);
      expect(cleared.remainingBudget, 920);
      expect(cleared.isOverBudget, isFalse);
    });

    test('over-budget is detected against the stored weekly budget', () {
      var plan = MealPlan.empty(userId: 'u1', date: DateTime(2026, 9, 16), weeklyBudget: 200);
      plan = plan
          .withSlot(PlanDay.tue, MealSlotType.lunch, biryani)
          .withSlot(PlanDay.wed, MealSlotType.lunch, thali);
      expect(plan.isOverBudget, isTrue);
      expect(plan.remainingBudget, -20);
    });

    test('slotsOn returns the day inside the week and null outside it', () {
      final plan = base.withSlot(PlanDay.sun, MealSlotType.dinner, dosa);
      expect(plan.slotsOn(DateTime(2026, 9, 20, 21))?.dinner, dosa);
      expect(plan.slotsOn(DateTime(2026, 9, 14))?.isEmpty, isTrue);
      expect(plan.slotsOn(DateTime(2026, 9, 21)), isNull);
      expect(plan.slotsOn(DateTime(2026, 9, 13, 23, 59)), isNull);
    });

    test('PlannedMeal.fromMeal snapshots the effective (discounted) price', () {
      const meal = Meal(
        id: 'm1',
        name: 'Masala Dosa',
        description: '',
        itemKey: 'masala-dosa',
        vendorId: 'v1',
        vendorName: 'South Express',
        vendorLocation: 'Near Birds Park',
        price: 55,
        discountedPrice: 50,
      );
      final planned = PlannedMeal.fromMeal(meal);
      expect(planned.price, 50);
      expect(planned.mealId, 'm1');
      expect(planned.vendorName, 'South Express');
    });
  });

  group('model round trip', () {
    final plan = MealPlan.empty(userId: 'u1', date: DateTime(2026, 9, 16), weeklyBudget: 1050)
        .withSlot(PlanDay.mon, MealSlotType.breakfast, dosa)
        .withSlot(PlanDay.wed, MealSlotType.lunch, thali)
        .withSlot(PlanDay.sun, MealSlotType.dinner, biryani);

    test('toMap then fromMap preserves every slot, budget and cost', () {
      final map = MealPlanModel.fromEntity(plan).toMap();
      expect(map['weekKey'], '2026-09-14');
      expect(map['plannedCost'], 270);
      expect(map['weeklyBudget'], 1050);

      final restored = MealPlanModel.fromMap('2026-09-14', map);
      expect(restored.hasSameSlotsAs(plan), isTrue);
      expect(restored.weekStart, plan.weekStart);
      expect(restored.userId, 'u1');
      expect(restored.weeklyBudget, 1050);
      expect(restored.plannedCost, 270);
      expect(restored.slotsFilled, 3);
    });

    test('daysToFirestore writes all 21 slot keys so merge writes clear removed slots', () {
      final days = MealPlanModel.fromEntity(plan).daysToFirestore();
      expect(days.keys, PlanDay.values.map((d) => d.key));
      for (final day in PlanDay.values) {
        final slots = days[day.key] as Map<String, dynamic>;
        expect(slots.keys, MealSlotType.values.map((s) => s.key));
      }
      final tuesday = days['tue'] as Map<String, dynamic>;
      final monday = days['mon'] as Map<String, dynamic>;
      expect(tuesday['lunch'], isNull);
      expect(monday['breakfast'], {
        'mealId': 'meal_dosa',
        'name': 'Masala Dosa',
        'vendorName': 'South Express',
        'price': 50.0,
      });
    });

    test('toFirestore uses server timestamps and only stamps createdAt on create', () {
      final model = MealPlanModel.fromEntity(plan);
      final create = model.toFirestore(isCreate: true);
      final update = model.toFirestore(isCreate: false);
      expect(create['updatedAt'], isA<FieldValue>());
      expect(create['createdAt'], isA<FieldValue>());
      expect(update.containsKey('createdAt'), isFalse);
      expect(update['weekStart'], isA<Timestamp>());
      expect(update['plannedCost'], 270);
      expect(update['weeklyBudget'], 1050);
    });

    test('fromMap tolerates missing days, empty slots and loosely typed values', () {
      final restored = MealPlanModel.fromMap('2026-09-14', {
        'weekKey': '2026-09-14',
        'weekStart': DateTime(2026, 9, 14),
        'userId': 'u1',
        'weeklyBudget': '900',
        'days': {
          'mon': {
            'breakfast': {'mealId': 'meal_dosa', 'name': 'Masala Dosa', 'vendorName': 'South Express', 'price': '50'},
            'lunch': {'name': 'no id so empty'},
            'dinner': null,
          },
          'thu': 'not a map',
        },
      });
      expect(restored.weeklyBudget, 900);
      expect(restored.slotFor(PlanDay.mon, MealSlotType.breakfast)?.price, 50);
      expect(restored.slotFor(PlanDay.mon, MealSlotType.lunch), isNull);
      expect(restored.slotFor(PlanDay.thu, MealSlotType.lunch), isNull);
      expect(restored.slotsFilled, 1);
    });

    test('fromMap derives the week start from the key when the timestamp is missing', () {
      final restored = MealPlanModel.fromMap('2026-09-14', const {'userId': 'u1'});
      expect(restored.weekKey, '2026-09-14');
      expect(restored.weekStart, DateTime(2026, 9, 14));
      expect(restored.weeklyBudget, isNull);
      expect(restored.isEmpty, isTrue);
    });

    test('a zero or negative stored budget is treated as unset', () {
      final restored = MealPlanModel.fromMap('2026-09-14', const {'weeklyBudget': 0});
      expect(restored.weeklyBudget, isNull);
      expect(restored.hasWeeklyBudget, isFalse);
    });
  });
}
