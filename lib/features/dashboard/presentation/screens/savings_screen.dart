import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:christone/config/theme/app_colors.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/core/utils/validators.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/savings_goal.dart';
import '../providers/dashboard_provider.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';

class SavingsScreen extends ConsumerWidget {
  const SavingsScreen({super.key});

  void _showAddGoalSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _AddSavingsGoalSheet(),
    );
  }

  void _showAddFundsSheet(BuildContext context, SavingsGoal goal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AddFundsSheet(goal: goal),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please login first')));
    }
    
    final savingsGoalsAsync = ref.watch(savingsGoalsProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Savings Goals'),
      ),
      body: savingsGoalsAsync.when(
        data: (goals) {
          if (goals.isEmpty) {
            return const EmptyState(
              icon: Icons.savings,
              title: 'No Savings Goals',
              message: 'Start saving by creating a goal!',
            );
          }
          
          return ListView.separated(
            padding: AppSpacing.edgeInsetsAllNormal,
            itemCount: goals.length,
            separatorBuilder: (_, __) => AppSpacing.gapNormal,
            itemBuilder: (context, index) {
              final goal = goals[index];
              return _buildGoalCard(context, goal);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddGoalSheet(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildGoalCard(BuildContext context, SavingsGoal goal) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: AppSpacing.edgeInsetsAllNormal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    goal.title,
                    style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                if (goal.isCompleted)
                  const Chip(
                    label: Text('Completed', style: TextStyle(fontSize: 10, color: Colors.white)),
                    backgroundColor: AppColors.success,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            AppSpacing.gapSmall,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  goal.currentAmount.asCurrency,
                  style: context.textTheme.titleLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'of ${goal.targetAmount.asCurrency}',
                  style: context.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                ),
              ],
            ),
            AppSpacing.gapSmall,
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: goal.progress,
                minHeight: 8,
                backgroundColor: context.colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  goal.isCompleted ? AppColors.success : AppColors.primary,
                ),
              ),
            ),
            AppSpacing.gapSmall,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${(goal.progress * 100).toStringAsFixed(1)}%'),
                if (goal.targetDate != null)
                  Text(
                    'Target: ${goal.targetDate!.formatted}',
                    style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
                  ),
              ],
            ),
            AppSpacing.gapNormal,
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: goal.isCompleted ? null : () => _showAddFundsSheet(context, goal),
                child: const Text('Add Funds'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddSavingsGoalSheet extends ConsumerStatefulWidget {
  const _AddSavingsGoalSheet();

  @override
  ConsumerState<_AddSavingsGoalSheet> createState() => _AddSavingsGoalSheetState();
}

class _AddSavingsGoalSheetState extends ConsumerState<_AddSavingsGoalSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime? _targetDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _saveGoal() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(authProvider).user;
    if (user == null) return;

    setState(() => _isLoading = true);

    final goal = SavingsGoal(
      id: const Uuid().v4(),
      userId: user.uid,
      title: _titleController.text.trim(),
      targetAmount: double.parse(_amountController.text),
      currentAmount: 0.0,
      targetDate: _targetDate,
      createdAt: DateTime.now(),
    );

    final repo = ref.read(dashboardRepositoryProvider);
    final result = await repo.addSavingsGoal(goal);

    if (mounted) {
      setState(() => _isLoading = false);
      result.fold(
        (failure) => AppSnackbar.showError(context, failure.message),
        (_) {
          Navigator.of(context).pop();
          AppSnackbar.showSuccess(context, 'Savings goal created');
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New Savings Goal', style: context.textTheme.titleLarge),
            AppSpacing.gapNormal,
            AppTextField(
              controller: _titleController,
              label: 'Goal Title (e.g. New Laptop)',
              validator: Validators.required('Title is required'),
            ),
            AppSpacing.gapNormal,
            AppTextField(
              controller: _amountController,
              label: 'Target Amount',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              prefixIcon: Icons.currency_rupee,
              validator: (val) {
                if (val == null || val.isEmpty) return 'Amount is required';
                if (double.tryParse(val) == null) return 'Enter a valid number';
                return null;
              },
            ),
            AppSpacing.gapNormal,
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 30)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                );
                if (picked != null) setState(() => _targetDate = picked);
              },
              child: IgnorePointer(
                child: AppTextField(
                  controller: TextEditingController(
                    text: _targetDate?.formatted ?? 'No target date',
                  ),
                  label: 'Target Date (Optional)',
                  enabled: false,
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
              ),
            ),
            AppSpacing.gapNormal,
            PrimaryButton(
              text: 'Create Goal',
              isLoading: _isLoading,
              onPressed: _saveGoal,
            ),
            AppSpacing.gapNormal,
          ],
        ),
      ),
    );
  }
}

class _AddFundsSheet extends ConsumerStatefulWidget {
  final SavingsGoal goal;
  const _AddFundsSheet({required this.goal});

  @override
  ConsumerState<_AddFundsSheet> createState() => _AddFundsSheetState();
}

class _AddFundsSheetState extends ConsumerState<_AddFundsSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _addFunds() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final addAmount = double.parse(_amountController.text);
    final updatedGoal = widget.goal.copyWith(
      currentAmount: widget.goal.currentAmount + addAmount,
    );

    final repo = ref.read(dashboardRepositoryProvider);
    final result = await repo.updateSavingsGoal(updatedGoal);

    if (mounted) {
      setState(() => _isLoading = false);
      result.fold(
        (failure) => AppSnackbar.showError(context, failure.message),
        (_) {
          Navigator.of(context).pop();
          AppSnackbar.showSuccess(context, 'Funds added successfully');
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Funds to ${widget.goal.title}', style: context.textTheme.titleLarge),
            AppSpacing.gapSmall,
            Text(
              'Remaining to target: ${(widget.goal.targetAmount - widget.goal.currentAmount).asCurrency}',
              style: context.textTheme.bodyMedium?.copyWith(color: Colors.grey),
            ),
            AppSpacing.gapNormal,
            AppTextField(
              controller: _amountController,
              label: 'Amount to Add',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              prefixIcon: Icons.currency_rupee,
              validator: (val) {
                if (val == null || val.isEmpty) return 'Amount is required';
                final amount = double.tryParse(val);
                if (amount == null) return 'Enter a valid number';
                if (amount <= 0) return 'Must be greater than 0';
                return null;
              },
            ),
            AppSpacing.gapNormal,
            PrimaryButton(
              text: 'Add Funds',
              isLoading: _isLoading,
              onPressed: _addFunds,
            ),
            AppSpacing.gapNormal,
          ],
        ),
      ),
    );
  }
}
