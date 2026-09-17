import 'dart:developer' as developer;

import 'package:christone/core/constants/firestore_paths.dart';
import 'package:christone/core/errors/failures.dart';
import 'package:christone/features/meals/data/models/meal_combo_model.dart';
import 'package:christone/features/meals/data/models/meal_model.dart';
import 'package:christone/features/meals/data/models/meal_plan_model.dart';
import 'package:christone/features/meals/data/models/offer_model.dart';
import 'package:christone/features/meals/data/models/vendor_model.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/entities/meal_combo.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:christone/features/meals/domain/entities/offer.dart';
import 'package:christone/features/meals/domain/entities/vendor.dart';
import 'package:christone/features/meals/domain/repositories/meals_repository_interface.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

class MealsRepository implements IMealsRepository {
  final FirebaseFirestore _firestore;

  MealsRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> get _vendors => _firestore.collection(FirestorePaths.vendors);
  CollectionReference<Map<String, dynamic>> get _meals => _firestore.collection(FirestorePaths.meals);
  CollectionReference<Map<String, dynamic>> get _combos => _firestore.collection(FirestorePaths.combos);
  CollectionReference<Map<String, dynamic>> get _offers => _firestore.collection(FirestorePaths.offers);

  DocumentReference<Map<String, dynamic>> _planDoc(String uid, String weekKey) =>
      _firestore.doc(FirestorePaths.mealPlanDoc(uid, weekKey));

  /// Parses every document with [parse], skipping (and logging) the ones that
  /// cannot be interpreted, and converts stream errors into [Failure]s.
  Stream<List<T>> _watchCollection<T>(
    Query<Map<String, dynamic>> query,
    T Function(DocumentSnapshot<Map<String, dynamic>> doc) parse,
    String context,
  ) {
    return query.snapshots().map((snapshot) {
      final result = <T>[];
      for (final doc in snapshot.docs) {
        try {
          result.add(parse(doc));
        } catch (e, st) {
          developer.log('Skipping malformed document in $context (${doc.id})',
              error: e, stackTrace: st, name: 'christone');
        }
      }
      return result;
    }).handleError((Object e, StackTrace st) {
      throw mapErrorToFailure(e, st, context);
    });
  }

  @override
  Stream<List<Vendor>> watchVendors() {
    return _watchCollection<Vendor>(_vendors, VendorModel.fromFirestore, 'watchVendors')
        .map((vendors) => vendors..sort((a, b) => a.name.compareTo(b.name)));
  }

  @override
  Stream<List<Meal>> watchMeals() {
    return _watchCollection<Meal>(_meals, MealModel.fromFirestore, 'watchMeals')
        .map((meals) => meals..sort((a, b) => a.name.compareTo(b.name)));
  }

  @override
  Stream<List<MealCombo>> watchCombos() {
    return _watchCollection<MealCombo>(_combos, MealComboModel.fromFirestore, 'watchCombos')
        .map((combos) => combos..sort((a, b) => a.name.compareTo(b.name)));
  }

  @override
  Stream<List<Offer>> watchActiveOffers() {
    // Only the single-field `isActive` filter runs on the server; the date
    // window is applied here so no composite index is required.
    return _watchCollection<Offer>(
      _offers.where('isActive', isEqualTo: true),
      OfferModel.fromFirestore,
      'watchActiveOffers',
    ).map((offers) {
      final now = DateTime.now();
      return offers.where((o) => o.isValidAt(now)).toList()
        ..sort((a, b) => a.validUntil.compareTo(b.validUntil));
    });
  }

  @override
  Future<Either<Failure, Meal>> getMealById(String id) async {
    try {
      final doc = await _meals.doc(id).get();
      if (!doc.exists) {
        return const Left(NotFoundFailure('This meal is no longer on the menu.'));
      }
      return Right(MealModel.fromFirestore(doc));
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'getMealById'));
    }
  }

  @override
  Stream<MealPlan?> watchMealPlan(String uid, String weekKey) {
    return _planDoc(uid, weekKey).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      try {
        return MealPlanModel.fromFirestore(snapshot);
      } catch (e, st) {
        developer.log('Malformed meal plan $weekKey', error: e, stackTrace: st, name: 'christone');
        return null;
      }
    }).handleError((Object e, StackTrace st) {
      throw mapErrorToFailure(e, st, 'watchMealPlan');
    });
  }

  @override
  Future<Either<Failure, MealPlan>> saveMealPlan(MealPlan plan) async {
    try {
      if (plan.userId.trim().isEmpty) {
        return const Left(ValidationFailure('Please sign in to save a meal plan.'));
      }
      if (MealPlan.parseWeekKey(plan.weekKey) == null) {
        return const Left(ValidationFailure('This week could not be identified.'));
      }
      final model = MealPlanModel.fromEntity(plan);
      final docRef = _planDoc(plan.userId, plan.weekKey);
      await _firestore.runTransaction((txn) async {
        final existing = await txn.get(docRef);
        txn.set(
          docRef,
          model.toFirestore(isCreate: !existing.exists),
          SetOptions(merge: true),
        );
      });
      return Right(plan);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'saveMealPlan'));
    }
  }
}
