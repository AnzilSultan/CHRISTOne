import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart' as entity;
import '../entities/budget.dart';
import '../entities/savings_goal.dart';

abstract class IDashboardRepository {
  Stream<List<entity.Transaction>> watchTransactions(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
    entity.TransactionType? type,
    String? category,
  });

  Future<Either<Failure, entity.Transaction>> addTransaction(entity.Transaction transaction);
  Future<Either<Failure, void>> deleteTransaction(String userId, String transactionId);

  Future<Either<Failure, Budget>> getCurrentBudget(String userId);
  Stream<Budget> watchCurrentBudget(String userId);
  Future<Either<Failure, Budget>> saveBudget(Budget budget);

  Stream<List<SavingsGoal>> watchSavingsGoals(String userId);
  Future<Either<Failure, SavingsGoal>> addSavingsGoal(SavingsGoal goal);
  Future<Either<Failure, SavingsGoal>> updateSavingsGoal(SavingsGoal goal);
  Future<Either<Failure, void>> deleteSavingsGoal(String userId, String goalId);

  Future<Either<Failure, Map<String, double>>> getSpendingByCategory(
      String userId, DateTime startDate, DateTime endDate);
}
