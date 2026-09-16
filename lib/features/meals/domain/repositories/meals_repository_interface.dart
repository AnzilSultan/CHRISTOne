import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/meal.dart';
import '../entities/meal_plan.dart';

abstract class IMealsRepository {
  Stream<List<Meal>> watchMeals({String? category, String? searchQuery});
  Future<Either<Failure, Meal>> getMealById(String id);
  Future<Either<Failure, List<Meal>>> getMealsByCategory(String category);
  Future<Either<Failure, List<Meal>>> searchMeals(String query);
  Future<Either<Failure, MealPlan>> getCurrentMealPlan(String userId);
  Future<Either<Failure, MealPlan>> saveMealPlan(MealPlan plan);
  Future<Either<Failure, List<Meal>>> getOffersAndDeals();
}
