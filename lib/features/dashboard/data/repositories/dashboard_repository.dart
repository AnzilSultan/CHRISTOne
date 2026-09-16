import 'dart:developer' as developer;

import 'package:christone/core/constants/firestore_paths.dart';
import 'package:christone/core/errors/failures.dart';
import 'package:christone/features/dashboard/data/models/savings_goal_model.dart';
import 'package:christone/features/dashboard/data/models/transaction_model.dart';
import 'package:christone/features/dashboard/domain/entities/savings_goal.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/domain/repositories/dashboard_repository_interface.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:dartz/dartz.dart';

class DashboardRepository implements IDashboardRepository {
  final FirebaseFirestore _firestore;

  DashboardRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> _transactions(String uid) =>
      _firestore.collection(FirestorePaths.userTransactions(uid));

  CollectionReference<Map<String, dynamic>> _savingsGoals(String uid) =>
      _firestore.collection(FirestorePaths.userSavingsGoals(uid));

  @override
  Stream<List<Transaction>> watchTransactions(String userId) {
    return _transactions(userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      final result = <Transaction>[];
      for (final doc in snapshot.docs) {
        try {
          result.add(TransactionModel.fromFirestore(doc));
        } on FormatException catch (e) {
          developer.log('Skipping malformed transaction', error: e, name: 'christone');
        }
      }
      return result;
    });
  }

  @override
  Future<Either<Failure, Transaction>> addTransaction(Transaction transaction) async {
    try {
      if (transaction.amount <= 0) {
        return const Left(ValidationFailure('Amount must be greater than zero.'));
      }
      if (transaction.title.trim().isEmpty) {
        return const Left(ValidationFailure('Please give the transaction a title.'));
      }

      final collection = _transactions(transaction.userId);
      final refId = transaction.sourceRefId;
      final isDerived = transaction.source != TransactionSource.manual && refId != null;

      final DocumentReference<Map<String, dynamic>> docRef = isDerived
          ? collection.doc(TransactionModel.deterministicId(transaction.source, refId))
          : (transaction.id.isEmpty ? collection.doc() : collection.doc(transaction.id));

      final model = TransactionModel.fromEntity(transaction.copyWith(id: docRef.id));

      if (isDerived) {
        // Create-only semantics: a second attempt for the same source record
        // must not produce a duplicate.
        await _firestore.runTransaction((txn) async {
          final existing = await txn.get(docRef);
          if (existing.exists) {
            throw const ConflictFailure('This income has already been recorded.');
          }
          txn.set(docRef, model.toFirestore(isCreate: true));
        });
      } else {
        await docRef.set(model.toFirestore(isCreate: true));
      }
      return Right(model);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'addTransaction'));
    }
  }

  @override
  Future<Either<Failure, Transaction>> updateTransaction(Transaction transaction) async {
    try {
      if (transaction.id.isEmpty) {
        return const Left(ValidationFailure('Cannot update a transaction without an id.'));
      }
      if (transaction.amount <= 0) {
        return const Left(ValidationFailure('Amount must be greater than zero.'));
      }
      final model = TransactionModel.fromEntity(transaction);
      await _transactions(transaction.userId)
          .doc(transaction.id)
          .set(model.toFirestore(isCreate: false), SetOptions(merge: true));
      return Right(model);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'updateTransaction'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransaction(String userId, String transactionId) async {
    try {
      await _transactions(userId).doc(transactionId).delete();
      return const Right(null);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'deleteTransaction'));
    }
  }

  @override
  Stream<List<SavingsGoal>> watchSavingsGoals(String userId) {
    return _savingsGoals(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(SavingsGoalModel.fromFirestore).toList(growable: false));
  }

  @override
  Future<Either<Failure, SavingsGoal>> addSavingsGoal(SavingsGoal goal) async {
    try {
      if (goal.targetAmount <= 0) {
        return const Left(ValidationFailure('Target amount must be greater than zero.'));
      }
      final docRef =
          goal.id.isEmpty ? _savingsGoals(goal.userId).doc() : _savingsGoals(goal.userId).doc(goal.id);
      final saved = goal.copyWith(id: docRef.id);
      await docRef.set(SavingsGoalModel.fromEntity(saved).toFirestore(isCreate: true));
      return Right(saved);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'addSavingsGoal'));
    }
  }

  @override
  Future<Either<Failure, SavingsGoal>> updateSavingsGoal(SavingsGoal goal) async {
    try {
      await _savingsGoals(goal.userId)
          .doc(goal.id)
          .set(SavingsGoalModel.fromEntity(goal).toFirestore(isCreate: false), SetOptions(merge: true));
      return Right(goal);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'updateSavingsGoal'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSavingsGoal(String userId, String goalId) async {
    try {
      await _savingsGoals(userId).doc(goalId).delete();
      return const Right(null);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'deleteSavingsGoal'));
    }
  }
}
