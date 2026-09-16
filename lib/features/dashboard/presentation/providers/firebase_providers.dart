import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart' as entity;
import 'package:christone/features/dashboard/domain/entities/budget.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final recentTransactionsProvider = StreamProvider<List<entity.Transaction>>((ref) {
  final user = ref.watch(authProvider).user;
  if (user == null) return Stream.value([]);
  
  return ref.watch(dashboardRepositoryProvider).watchTransactions(user.uid);
});

final currentBudgetProvider = StreamProvider<Budget>((ref) async* {
  final user = ref.watch(authProvider).user;
  if (user == null) {
    yield Budget(
      id: '',
      userId: '',
      totalBudget: 15000,
      categoryBudgets: {},
      monthYear: '',
      createdAt: DateTime.now(),
    );
    return;
  }
  
  final repo = ref.watch(dashboardRepositoryProvider);
  final result = await repo.getCurrentBudget(user.uid);
  
  yield result.fold(
    (l) => Budget(
      id: '',
      userId: user.uid,
      totalBudget: user.monthlyBudget,
      categoryBudgets: {},
      monthYear: '',
      createdAt: DateTime.now(),
    ),
    (budget) => budget,
  );
});
