import 'package:christone/core/errors/failures.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/entities/meal_combo.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:christone/features/meals/domain/entities/offer.dart';
import 'package:christone/features/meals/domain/entities/vendor.dart';
import 'package:dartz/dartz.dart';

abstract class IMealsRepository {
  /// Every vendor, name-sorted. Stream errors are [Failure]s.
  Stream<List<Vendor>> watchVendors();

  /// The whole catalogue (including unavailable items so the UI can mark
  /// them); filtering happens in memory.
  Stream<List<Meal>> watchMeals();

  Stream<List<MealCombo>> watchCombos();

  /// Offers flagged active whose validity window contains now.
  Stream<List<Offer>> watchActiveOffers();

  /// [NotFoundFailure] when the document does not exist.
  Future<Either<Failure, Meal>> getMealById(String id);

  /// The plan for [weekKey], or null when the student has not planned that
  /// week yet (which is not an error).
  Stream<MealPlan?> watchMealPlan(String uid, String weekKey);

  /// Upserts the whole week (set with merge) at users/{uid}/mealPlans/{weekKey}.
  Future<Either<Failure, MealPlan>> saveMealPlan(MealPlan plan);
}
