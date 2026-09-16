import 'package:christone/core/errors/failures.dart';
import 'package:christone/features/dashboard/domain/entities/savings_goal.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:dartz/dartz.dart';

abstract class IDashboardRepository {
  /// Live list of every transaction for the user, newest first.
  Stream<List<Transaction>> watchTransactions(String userId);

  /// Persists a transaction. For non-manual sources the document id is derived
  /// from the source reference and a [ConflictFailure] is returned if that
  /// reference was already recorded.
  Future<Either<Failure, Transaction>> addTransaction(Transaction transaction);

  Future<Either<Failure, Transaction>> updateTransaction(Transaction transaction);

  Future<Either<Failure, void>> deleteTransaction(String userId, String transactionId);

  Stream<List<SavingsGoal>> watchSavingsGoals(String userId);
  Future<Either<Failure, SavingsGoal>> addSavingsGoal(SavingsGoal goal);
  Future<Either<Failure, SavingsGoal>> updateSavingsGoal(SavingsGoal goal);
  Future<Either<Failure, void>> deleteSavingsGoal(String userId, String goalId);
}
