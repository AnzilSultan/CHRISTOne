import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:christone/config/theme/app_colors.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';

import '../../domain/entities/transaction.dart' as entity;
import '../providers/firebase_providers.dart';
import '../providers/dashboard_provider.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  String _searchQuery = '';
  
  @override
  Widget build(BuildContext context) {
    final filterType = ref.watch(transactionTypeFilterProvider);
    final transactionsAsync = ref.watch(recentTransactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Transactions'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: AppTextField(
              label: 'Search',
              hint: 'Search transactions...',
              prefixIcon: Icons.search,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: filterType == null,
                  onSelected: (selected) {
                    if (selected) {
                      ref.read(transactionTypeFilterProvider.notifier).state = null;
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Income'),
                  selected: filterType == entity.TransactionType.income,
                  onSelected: (selected) {
                    ref.read(transactionTypeFilterProvider.notifier).state = 
                        selected ? entity.TransactionType.income : null;
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Expense'),
                  selected: filterType == entity.TransactionType.expense,
                  onSelected: (selected) {
                    ref.read(transactionTypeFilterProvider.notifier).state = 
                        selected ? entity.TransactionType.expense : null;
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) {
                var filtered = transactions;
                if (filterType != null) {
                  filtered = filtered.where((t) => t.type == filterType).toList();
                }
                
                if (_searchQuery.isNotEmpty) {
                  filtered = filtered.where((t) => 
                    t.title.toLowerCase().contains(_searchQuery) ||
                    t.category.displayName.toLowerCase().contains(_searchQuery)
                  ).toList();
                }

                if (filtered.isEmpty) {
                  return const EmptyState(
                    icon: Icons.search_off,
                    title: 'No results found',
                    message: 'Try adjusting your filters or search query.',
                  );
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  padding: const EdgeInsets.all(16),
                  itemBuilder: (context, index) {
                    final transaction = filtered[index];
                    return _buildTransactionItem(context, transaction);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(BuildContext context, entity.Transaction transaction) {
    final isIncome = transaction.type == entity.TransactionType.income;
    return Dismissible(
      key: Key(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Transaction?'),
            content: const Text('Are you sure you want to delete this transaction?'),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete', style: TextStyle(color: AppColors.error))),
            ],
          ),
        );
      },
      onDismissed: (_) async {
        try {
          final result = await ref.read(dashboardRepositoryProvider).deleteTransaction(
                transaction.userId,
                transaction.id,
              );
          if (context.mounted) {
            result.fold(
              (l) => AppSnackbar.showError(context, l.message),
              (r) => AppSnackbar.showSuccess(context, 'Transaction deleted'),
            );
          }
        } catch (e) {
          if (context.mounted) {
            AppSnackbar.showError(context, e.toString());
          }
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: transaction.category.categoryColor(context).withValues(alpha: 0.2),
            child: Icon(
              transaction.category.icon,
              color: transaction.category.categoryColor(context),
            ),
          ),
          title: Text(transaction.title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(transaction.category.displayName, style: const TextStyle(fontSize: 10)),
              ),
              const SizedBox(width: 8),
              Text(transaction.date.formatted, style: const TextStyle(fontSize: 12)),
            ],
          ),
          trailing: Text(
            '${isIncome ? '+' : '-'}${transaction.amount.asCurrency}',
            style: TextStyle(
              color: isIncome ? AppColors.success : AppColors.error,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
