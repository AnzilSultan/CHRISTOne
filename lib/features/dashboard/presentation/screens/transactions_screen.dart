import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/dashboard/presentation/widgets/transaction_tile.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/modals/transaction_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Every transaction, grouped by day, with search and type/category filters.
/// Tap a row to edit it in the shared modal; swipe left to delete.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  static const double _bottomClearance = 96;

  final _searchController = TextEditingController();
  String _query = '';
  TransactionCategory? _category;

  /// Ids whose delete succeeded but which the stream may not have dropped
  /// yet, so a dismissed row is never rebuilt into the tree.
  final Set<String> _deletedIds = <String>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _hasFilters(TransactionType? type) => _query.trim().isNotEmpty || _category != null || type != null;

  void _clearFilters() {
    _searchController.clear();
    ref.read(transactionTypeFilterProvider.notifier).state = null;
    setState(() {
      _query = '';
      _category = null;
    });
  }

  void _setType(TransactionType? type) {
    ref.read(transactionTypeFilterProvider.notifier).state = type;
    final category = _category;
    if (type != null && category != null && category.isIncome != (type == TransactionType.income)) {
      setState(() => _category = null);
    }
  }

  List<Transaction> _filter(List<Transaction> all, TransactionType? type) {
    final q = _query.trim().toLowerCase();
    final filtered = all.where((t) {
      if (_deletedIds.contains(t.id)) return false;
      if (type != null && t.type != type) return false;
      if (_category != null && t.category != _category) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) || (t.notes?.toLowerCase().contains(q) ?? false);
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }

  Future<void> _edit(Transaction transaction) async {
    final saved = await showTransactionModal(context, existing: transaction);
    if (saved && mounted) AppSnackbar.showSuccess(context, 'Transaction updated');
  }

  /// Confirms, performs the delete and only reports success when Firestore
  /// accepted it. Returning false keeps the row in place.
  Future<bool> _confirmAndDelete(Transaction transaction) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: Text(
          '"${transaction.title}" (${transaction.amount.asCurrency}) will be removed permanently.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: context.colorScheme.error,
              foregroundColor: context.colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return false;

    final uid = ref.read(currentUidProvider) ?? transaction.userId;
    final result = await ref.read(dashboardRepositoryProvider).deleteTransaction(uid, transaction.id);
    if (!mounted) return false;

    return result.fold(
      (failure) {
        AppSnackbar.showError(context, failure.message);
        return false;
      },
      (_) {
        _deletedIds.add(transaction.id);
        AppSnackbar.showSuccess(context, 'Transaction deleted');
        return true;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final type = ref.watch(transactionTypeFilterProvider);
    final transactions = ref.watch(transactionsProvider);
    final categories = type == null ? TransactionCategory.values : TransactionCategory.forType(type);

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search by title or notes',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                children: [
                  _TypeChip(label: 'All', selected: type == null, onTap: () => _setType(null)),
                  _TypeChip(
                    label: 'Income',
                    selected: type == TransactionType.income,
                    onTap: () => _setType(TransactionType.income),
                  ),
                  _TypeChip(
                    label: 'Expense',
                    selected: type == TransactionType.expense,
                    onTap: () => _setType(TransactionType.expense),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                children: [
                  _CategoryChip(
                    label: 'All categories',
                    selected: _category == null,
                    onTap: () => setState(() => _category = null),
                  ),
                  for (final category in categories)
                    _CategoryChip(
                      label: category.displayName,
                      icon: category.icon,
                      selected: _category == category,
                      onTap: () => setState(() => _category = category),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: transactions.when(
                skipLoadingOnReload: true,
                skipLoadingOnRefresh: true,
                loading: () => Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: ShimmerLoading.list(count: 5),
                ),
                error: (error, _) => ErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(transactionsProvider),
                ),
                data: (all) {
                  _deletedIds.removeWhere((id) => !all.any((t) => t.id == id));
                  if (all.isEmpty) {
                    return const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No transactions yet',
                      message: 'Tap + below to record your first expense or income.',
                    );
                  }
                  final filtered = _filter(all, type);
                  if (filtered.isEmpty) {
                    return EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matches',
                      message: 'Nothing matches the current search and filters.',
                      actionLabel: _hasFilters(type) ? 'Clear filters' : null,
                      onAction: _hasFilters(type) ? _clearFilters : null,
                    );
                  }
                  return _GroupedList(
                    transactions: filtered,
                    onEdit: _edit,
                    onConfirmDelete: _confirmAndDelete,
                    bottomClearance: _bottomClearance,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: FilterChip(
        avatar: icon == null ? null : Icon(icon, size: 16),
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

/// Header for one day's group of transactions.
class _DayHeader {
  final DateTime day;
  final double net;

  const _DayHeader(this.day, this.net);
}

class _GroupedList extends StatelessWidget {
  final List<Transaction> transactions;
  final Future<void> Function(Transaction) onEdit;
  final Future<bool> Function(Transaction) onConfirmDelete;
  final double bottomClearance;

  const _GroupedList({
    required this.transactions,
    required this.onEdit,
    required this.onConfirmDelete,
    required this.bottomClearance,
  });

  /// Flattens the newest-first list into day headers followed by their rows.
  List<Object> _rows() {
    final rows = <Object>[];
    DateTime? currentDay;
    var dayNet = 0.0;
    var headerIndex = -1;
    for (final t in transactions) {
      final day = FinancialCalculator.startOfDay(t.date);
      if (day != currentDay) {
        if (headerIndex >= 0) rows[headerIndex] = _DayHeader(currentDay!, dayNet);
        currentDay = day;
        dayNet = 0;
        headerIndex = rows.length;
        rows.add(_DayHeader(day, 0));
      }
      dayNet += t.signedAmount;
      rows.add(t);
    }
    if (headerIndex >= 0) rows[headerIndex] = _DayHeader(currentDay!, dayNet);
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows();
    final income = FinancialCalculator.sumOf(transactions, TransactionType.income);
    final expense = FinancialCalculator.sumOf(transactions, TransactionType.expense);

    return ListView.builder(
      padding: EdgeInsets.only(bottom: bottomClearance),
      itemCount: rows.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _TotalsBar(income: income, expense: expense, count: transactions.length);
        }
        final row = rows[index - 1];
        if (row is _DayHeader) return _DayHeaderTile(header: row);
        final transaction = row as Transaction;
        return Dismissible(
          key: ValueKey('tx-${transaction.id}'),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => onConfirmDelete(transaction),
          background: Container(
            color: context.colorScheme.errorContainer,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: AppSpacing.xl),
            child: Icon(Icons.delete_outline_rounded, color: context.colorScheme.onErrorContainer),
          ),
          child: TransactionTile(
            transaction: transaction,
            showDate: false,
            onTap: () => onEdit(transaction),
          ),
        );
      },
    );
  }
}

class _TotalsBar extends StatelessWidget {
  final double income;
  final double expense;
  final int count;

  const _TotalsBar({required this.income, required this.expense, required this.count});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final net = income - expense;
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count ${count == 1 ? 'transaction' : 'transactions'}',
            style: context.textTheme.labelMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(child: _Total(label: 'Income', value: income.asCurrency, color: colors.income)),
              Expanded(child: _Total(label: 'Expenses', value: expense.asCurrency, color: colors.expense)),
              Expanded(
                child: _Total(
                  label: 'Net',
                  value: net < 0 ? '-${net.abs().asCurrency}' : net.asCurrency,
                  color: net < 0 ? colors.expense : colors.savings,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Total({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: color),
          ),
        ),
      ],
    );
  }
}

class _DayHeaderTile extends StatelessWidget {
  final _DayHeader header;

  const _DayHeaderTile({required this.header});

  @override
  Widget build(BuildContext context) {
    final net = header.net;
    final netColor = net < 0 ? context.appColors.expense : context.appColors.income;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              header.day.relativeDate,
              style: context.textTheme.labelLarge?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            net < 0 ? '-${net.abs().asCurrency}' : '+${net.asCurrency}',
            style: context.textTheme.labelMedium?.copyWith(color: netColor, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
