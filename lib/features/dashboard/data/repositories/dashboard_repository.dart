import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/constants/firestore_paths.dart';
import '../../domain/repositories/dashboard_repository_interface.dart';
import '../../domain/entities/transaction.dart' as entity;
import '../../domain/entities/budget.dart';
import '../../domain/entities/savings_goal.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/savings_goal_model.dart';
import 'package:christone/core/extensions/date_extensions.dart';

class DashboardRepository implements IDashboardRepository {
  final FirebaseFirestore _firestore;

  DashboardRepository(this._firestore);

  @override
  Stream<List<entity.Transaction>> watchTransactions(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
    entity.TransactionType? type,
    String? category,
  }) {
    Query query = _firestore
        .collection(FirestorePaths.users)
        .doc(userId)
        .collection('transactions')
        .orderBy('date', descending: true);

    if (startDate != null) {
      query = query.where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
    }
    if (endDate != null) {
      query = query.where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate));
    }
    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }
    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => TransactionModel.fromFirestore(doc)).toList();
    });
  }

  @override
  Future<Either<Failure, entity.Transaction>> addTransaction(entity.Transaction transaction) async {
    try {
      final txCollection = _firestore
          .collection(FirestorePaths.users)
          .doc(transaction.userId)
          .collection('transactions');

      final docRef = transaction.id.isEmpty ? txCollection.doc() : txCollection.doc(transaction.id);
      final generatedId = docRef.id;

      final model = TransactionModel(
        id: generatedId,
        userId: transaction.userId,
        title: transaction.title,
        description: transaction.description,
        amount: transaction.amount,
        type: transaction.type,
        category: transaction.category,
        date: transaction.date,
        note: transaction.note,
        createdAt: transaction.createdAt,
      );

      await docRef.set(model.toFirestore());
      return Right(transaction.copyWith(id: generatedId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransaction(String userId, String transactionId) async {
    try {
      await _firestore
          .collection(FirestorePaths.users)
          .doc(userId)
          .collection('transactions')
          .doc(transactionId)
          .delete();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Budget>> getCurrentBudget(String userId) async {
    try {
      final now = DateTime.now();
      final monthYear = now.monthYear;
      
      final querySnapshot = await _firestore
          .collection(FirestorePaths.users)
          .doc(userId)
          .collection('budgets')
          .where('monthYear', isEqualTo: monthYear)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return Right(BudgetModel.fromFirestore(querySnapshot.docs.first));
      } else {
        // Return a default budget if none exists
        final defaultBudget = Budget(
          id: _firestore.collection('budgets').doc().id,
          userId: userId,
          totalBudget: 15000, // defaultMonthlyBudget
          categoryBudgets: {},
          monthYear: monthYear,
          createdAt: DateTime.now(),
        );
        return Right(defaultBudget);
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Budget>> saveBudget(Budget budget) async {
    try {
      final model = BudgetModel(
        id: budget.id,
        userId: budget.userId,
        totalBudget: budget.totalBudget,
        categoryBudgets: budget.categoryBudgets,
        monthYear: budget.monthYear,
        createdAt: budget.createdAt,
      );

      await _firestore
          .collection(FirestorePaths.users)
          .doc(budget.userId)
          .collection('budgets')
          .doc(budget.id)
          .set(model.toFirestore());

      return Right(budget);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<SavingsGoal>> watchSavingsGoals(String userId) {
    return _firestore
        .collection(FirestorePaths.users)
        .doc(userId)
        .collection('savings_goals')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => SavingsGoalModel.fromFirestore(doc)).toList();
    });
  }

  @override
  Future<Either<Failure, SavingsGoal>> addSavingsGoal(SavingsGoal goal) async {
    try {
      final model = SavingsGoalModel(
        id: goal.id,
        userId: goal.userId,
        title: goal.title,
        description: goal.description,
        targetAmount: goal.targetAmount,
        currentAmount: goal.currentAmount,
        targetDate: goal.targetDate,
        createdAt: goal.createdAt,
      );

      await _firestore
          .collection(FirestorePaths.users)
          .doc(goal.userId)
          .collection('savings_goals')
          .doc(goal.id)
          .set(model.toFirestore());

      return Right(goal);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SavingsGoal>> updateSavingsGoal(SavingsGoal goal) async {
    try {
      final model = SavingsGoalModel(
        id: goal.id,
        userId: goal.userId,
        title: goal.title,
        description: goal.description,
        targetAmount: goal.targetAmount,
        currentAmount: goal.currentAmount,
        targetDate: goal.targetDate,
        createdAt: goal.createdAt,
      );

      await _firestore
          .collection(FirestorePaths.users)
          .doc(goal.userId)
          .collection('savings_goals')
          .doc(goal.id)
          .update(model.toFirestore());

      return Right(goal);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSavingsGoal(String userId, String goalId) async {
    try {
      await _firestore
          .collection(FirestorePaths.users)
          .doc(userId)
          .collection('savings_goals')
          .doc(goalId)
          .delete();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, double>>> getSpendingByCategory(
      String userId, DateTime startDate, DateTime endDate) async {
    try {
      final querySnapshot = await _firestore
          .collection(FirestorePaths.users)
          .doc(userId)
          .collection('transactions')
          .where('type', isEqualTo: entity.TransactionType.expense.name)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();

      final Map<String, double> categoryTotals = {};
      
      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        final category = data['category'] as String;
        final amount = (data['amount'] as num).toDouble();
        
        categoryTotals[category] = (categoryTotals[category] ?? 0) + amount;
      }

      return Right(categoryTotals);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
