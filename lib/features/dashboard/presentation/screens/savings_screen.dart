import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/core/utils/validators.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/dashboard/domain/entities/savings_goal.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _GoalAction { edit, delete }

/// Savings goals with create, edit, add-funds and delete. Sheets perform the
/// write and pop with `true` only after Firestore accepted it; the screen
/// then reports success with its own (still mounted) context.
class SavingsScreen extends ConsumerStatefulWidget {
  const SavingsScreen({super.key});

  @override
  ConsumerState<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends ConsumerState<SavingsScreen> {
  static const double _bottomClearance = 96;

  Future<bool> _openSheet(Widget sheet) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => sheet,
    );
    return saved ?? false;
  }

  Future<void> _createGoal() async {
    final saved = await _openSheet(const _GoalFormSheet());
    if (saved && mounted) AppSnackbar.showSuccess(context, 'Savings goal created');
  }

  Future<void> _editGoal(SavingsGoal goal) async {
    final saved = await _openSheet(_GoalFormSheet(existing: goal));
    if (saved && mounted) AppSnackbar.showSuccess(context, 'Savings goal updated');
  }

  Future<void> _addFunds(SavingsGoal goal) async {
    final saved = await _openSheet(_AddFundsSheet(goal: goal));
    if (saved && mounted) AppSnackbar.showSuccess(context, 'Funds added to ${goal.title}');
  }

  Future<void> _deleteGoal(SavingsGoal goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete goal?'),
        content: Text('"${goal.title}" and its progress will be removed permanently.'),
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
    if (confirmed != true || !mounted) return;

    final uid = ref.read(currentUidProvider) ?? goal.userId;
    final result = await ref.read(dashboardRepositoryProvider).deleteSavingsGoal(uid, goal.id);
    if (!mounted) return;
    result.fold(
      (failure) => AppSnackbar.showError(context, failure.message),
      (_) => AppSnackbar.showSuccess(context, 'Savings goal deleted'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(savingsGoalsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Savings goals'),
        actions: [
          TextButton.icon(
            onPressed: _createGoal,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: const Text('New goal'),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        top: false,
        child: goals.when(
          skipLoadingOnReload: true,
          skipLoadingOnRefresh: true,
          loading: () => Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ShimmerLoading.list(count: 3),
          ),
          error: (error, _) => ErrorState(
            error: error,
            onRetry: () => ref.invalidate(savingsGoalsProvider),
          ),
          data: (list) {
            if (list.isEmpty) {
              return EmptyState(
                icon: Icons.savings_outlined,
                title: 'No savings goals yet',
                message: 'Set a target for something you are saving for and track it here.',
                actionLabel: 'Create a goal',
                onAction: _createGoal,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, _bottomClearance),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) => _GoalCard(
                goal: list[index],
                onAddFunds: () => _addFunds(list[index]),
                onEdit: () => _editGoal(list[index]),
                onDelete: () => _deleteGoal(list[index]),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final SavingsGoal goal;
  final VoidCallback onAddFunds;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _GoalCard({
    required this.goal,
    required this.onAddFunds,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final accent = goal.isCompleted ? colors.success : colors.savings;
    final remaining = (goal.targetAmount - goal.currentAmount).clamp(0.0, double.infinity);
    final targetDate = goal.targetDate;
    final description = goal.description;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    goal.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (goal.isCompleted) ...[
                  const SizedBox(width: AppSpacing.sm),
                  const StatusBadge(label: 'Completed', status: BadgeStatus.completed),
                ],
                PopupMenuButton<_GoalAction>(
                  tooltip: 'Goal options',
                  padding: EdgeInsets.zero,
                  onSelected: (action) {
                    switch (action) {
                      case _GoalAction.edit:
                        onEdit();
                      case _GoalAction.delete:
                        onDelete();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: _GoalAction.edit,
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Edit goal'),
                      ),
                    ),
                    PopupMenuItem(
                      value: _GoalAction.delete,
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.delete_outline_rounded),
                        title: Text('Delete goal'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (description != null && description.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      goal.currentAmount.asCurrency,
                      style: context.textTheme.headlineMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'of ${goal.targetAmount.asCurrency}',
                  style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: LinearProgressIndicator(
                value: goal.progress,
                minHeight: 8,
                backgroundColor: context.colorScheme.surfaceContainerHighest,
                color: accent,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Text(
                  '${(goal.progress * 100).toStringAsFixed(0)}%',
                  style: context.textTheme.labelLarge?.copyWith(color: accent, fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    goal.isCompleted ? 'Target reached' : '${remaining.asCurrency} to go',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                  ),
                ),
                if (targetDate != null)
                  Text(
                    'By ${targetDate.formattedShort}',
                    style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: goal.isCompleted ? null : onAddFunds,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add funds'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared chrome for the bottom sheets: handle, title, keyboard padding.
class _SheetScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SheetScaffold({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.lg),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _GoalFormSheet extends ConsumerStatefulWidget {
  final SavingsGoal? existing;

  const _GoalFormSheet({this.existing});

  @override
  ConsumerState<_GoalFormSheet> createState() => _GoalFormSheetState();
}

class _GoalFormSheetState extends ConsumerState<_GoalFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _targetController = TextEditingController();
  DateTime? _targetDate;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _titleController.text = existing.title;
      _descriptionController.text = existing.description ?? '';
      _targetController.text = existing.targetAmount % 1 == 0
          ? existing.targetAmount.toStringAsFixed(0)
          : existing.targetAmount.toStringAsFixed(2);
      _targetDate = existing.targetDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _targetDate ?? now.add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: now,
      lastDate: DateTime(now.year + 10),
      helpText: 'Target date',
    );
    if (picked != null && mounted) setState(() => _targetDate = picked);
  }

  Future<void> _save() async {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final uid = ref.read(currentUidProvider);
    if (uid == null) {
      AppSnackbar.showError(context, 'Please sign in again to manage savings goals.');
      return;
    }

    setState(() => _isSaving = true);
    final target = double.parse(_targetController.text.trim());
    final description = _descriptionController.text.trim();
    final existing = widget.existing;
    final goal = SavingsGoal(
      id: existing?.id ?? '',
      userId: existing?.userId.isNotEmpty == true ? existing!.userId : uid,
      title: _titleController.text.trim(),
      description: description.isEmpty ? null : description,
      targetAmount: target,
      currentAmount: existing?.currentAmount ?? 0,
      targetDate: _targetDate,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    final repository = ref.read(dashboardRepositoryProvider);
    final result = existing == null
        ? await repository.addSavingsGoal(goal)
        : await repository.updateSavingsGoal(goal);
    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() => _isSaving = false);
        AppSnackbar.showError(context, failure.message);
      },
      (_) => Navigator.of(context).pop(true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final targetDate = _targetDate;
    return _SheetScaffold(
      title: _isEditing ? 'Edit savings goal' : 'New savings goal',
      children: [
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _titleController,
                label: 'Goal',
                hint: 'e.g. New laptop',
                textCapitalization: TextCapitalization.sentences,
                maxLength: 60,
                enabled: !_isSaving,
                validator: Validators.required('Give the goal a name'),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                controller: _targetController,
                label: 'Target amount',
                hint: '0',
                prefixIcon: Icons.currency_rupee_rounded,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,8}(\.\d{0,2})?$'))],
                enabled: !_isSaving,
                validator: Validators.amount,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                controller: _descriptionController,
                label: 'Notes (optional)',
                hint: 'What is this for?',
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                maxLength: 140,
                enabled: !_isSaving,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Target date (optional)',
                style: context.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSaving ? null : _pickDate,
                      icon: const Icon(Icons.calendar_today_rounded, size: 18),
                      label: Text(
                        targetDate == null ? 'Choose a date' : targetDate.formatted,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  if (targetDate != null)
                    IconButton(
                      tooltip: 'Clear date',
                      onPressed: _isSaving ? null : () => setState(() => _targetDate = null),
                      icon: const Icon(Icons.close_rounded),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                text: _isEditing ? 'Save changes' : 'Create goal',
                isLoading: _isSaving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ],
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
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final amount = double.parse(_amountController.text.trim());
    final updated = widget.goal.copyWith(currentAmount: widget.goal.currentAmount + amount);

    final result = await ref.read(dashboardRepositoryProvider).updateSavingsGoal(updated);
    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() => _isSaving = false);
        AppSnackbar.showError(context, failure.message);
      },
      (_) => Navigator.of(context).pop(true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;
    final remaining = (goal.targetAmount - goal.currentAmount).clamp(0.0, double.infinity);
    return _SheetScaffold(
      title: 'Add funds',
      children: [
        Text(
          goal.title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${goal.currentAmount.asCurrency} saved • ${remaining.asCurrency} to go',
          textAlign: TextAlign.center,
          style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.lg),
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: AppTextField(
            controller: _amountController,
            label: 'Amount to add',
            hint: '0',
            prefixIcon: Icons.currency_rupee_rounded,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,8}(\.\d{0,2})?$'))],
            enabled: !_isSaving,
            validator: Validators.amount,
            onFieldSubmitted: (_) => _save(),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        PrimaryButton(
          text: 'Add funds',
          isLoading: _isSaving,
          onPressed: _save,
        ),
      ],
    );
  }
}
