import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/constants/firestore_paths.dart';
import '../../domain/entities/meal.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/repositories/meals_repository_interface.dart';
import '../models/meal_model.dart';
import '../models/meal_plan_model.dart';

class MealsRepository implements IMealsRepository {
  final FirebaseFirestore _firestore;

  MealsRepository(this._firestore);

  @override
  Stream<List<Meal>> watchMeals({String? category, String? searchQuery}) {
    Query query = _firestore.collection(FirestorePaths.meals);
    
    if (category != null && category.isNotEmpty && category != 'All') {
      query = query.where('category', isEqualTo: category.toLowerCase());
    }
    
    return query.snapshots().map((snapshot) {
      final meals = snapshot.docs.map((doc) => MealModel.fromFirestore(doc).toEntity()).toList();
      
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final queryLower = searchQuery.toLowerCase();
        return meals.where((meal) => 
          meal.name.toLowerCase().contains(queryLower) ||
          meal.vendorName.toLowerCase().contains(queryLower)
        ).toList();
      }
      
      return meals;
    });
  }

  @override
  Future<Either<Failure, Meal>> getMealById(String id) async {
    try {
      final doc = await _firestore.collection(FirestorePaths.meals).doc(id).get();
      if (doc.exists) {
        return Right(MealModel.fromFirestore(doc).toEntity());
      } else {
        return Left(ServerFailure('Meal not found'));
      }
    } catch (e) {
      return Left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Meal>>> getMealsByCategory(String category) async {
    try {
      final snapshot = await _firestore
          .collection(FirestorePaths.meals)
          .where('category', isEqualTo: category.toLowerCase())
          .get();
          
      final meals = snapshot.docs.map((doc) => MealModel.fromFirestore(doc).toEntity()).toList();
      return Right(meals);
    } catch (e) {
      return Left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Meal>>> searchMeals(String query) async {
    try {
      final snapshot = await _firestore.collection(FirestorePaths.meals).get();
      
      final queryLower = query.toLowerCase();
      final meals = snapshot.docs
          .map((doc) => MealModel.fromFirestore(doc).toEntity())
          .where((meal) => 
            meal.name.toLowerCase().contains(queryLower) ||
            meal.vendorName.toLowerCase().contains(queryLower)
          ).toList();
          
      return Right(meals);
    } catch (e) {
      return Left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, MealPlan>> getCurrentMealPlan(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(FirestorePaths.mealPlans)
          .where('userId', isEqualTo: userId)
          .orderBy('weekStartDate', descending: true)
          .limit(1)
          .get();
          
      if (snapshot.docs.isNotEmpty) {
        return Right(MealPlanModel.fromFirestore(snapshot.docs.first).toEntity());
      } else {
        return Left(ServerFailure('Meal plan not found'));
      }
    } catch (e) {
      return Left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, MealPlan>> saveMealPlan(MealPlan plan) async {
    try {
      final model = MealPlanModel.fromEntity(plan);
      
      if (plan.id.isEmpty) {
        final docRef = await _firestore.collection(FirestorePaths.mealPlans).add(model.toFirestore());
        return Right(plan.copyWith(id: docRef.id));
      } else {
        await _firestore.collection(FirestorePaths.mealPlans).doc(plan.id).update(model.toFirestore());
        return Right(plan);
      }
    } catch (e) {
      return Left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Meal>>> getOffersAndDeals() async {
    try {
      final snapshot = await _firestore
          .collection(FirestorePaths.meals)
          .where('discountedPrice', isNull: false)
          .get();
          
      final meals = snapshot.docs.map((doc) => MealModel.fromFirestore(doc).toEntity()).toList();
      
      // Sort by highest discount
      meals.sort((a, b) {
        final discountA = a.price - (a.discountedPrice ?? a.price);
        final discountB = b.price - (b.discountedPrice ?? b.price);
        return discountB.compareTo(discountA);
      });
      
      return Right(meals);
    } catch (e) {
      return Left(FirestoreFailure(e.toString()));
    }
  }
}
