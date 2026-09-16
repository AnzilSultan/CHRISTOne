import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/utils/validators.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart' as entity;
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/notifications/domain/services/budget_alert_service.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the single reusable transaction sheet. Resolves to true when a
/// transaction was saved.
Future<bool> showTransactionModal(
  BuildContext context, {
  entity.TransactionType initialType = entity.TransactionType.expense,
  entity.TransactionCategory? initialCategory,
  double? initialAmount,
  String? initialTitle,
  String? initialNotes,
  entity.Transaction? existing,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: context.colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (context) => TransactionModal(
      initialType: initialType,
      initialCategory: initialCategory,
      initialAmount: initialAmount,
      initialTitle: initialTitle,
      initialNotes: initialNotes,
      existing: existing,
    ),
  );
  return saved ?? false;
}

class TransactionModal extends ConsumerStatefulWidget {
  const TransactionModal({
    super.key,
    this.initialType = entity.TransactionType.expense,
    this.initialCategory,
    this.initialAmount,
    this.initialTitle,
    this.initialNotes,
    this.existing,
  });

  final entity.TransactionType initialType;
  final entity.TransactionCategory? initialCategory;
  final double? initialAmount;
  final String? initialTitle;
  final String? initialNotes;

  /// When set, the sheet edits this transaction instead of creating one.
  final entity.Transaction? existing;

  @override
  ConsumerState<TransactionModal> createState() => _TransactionModalState();
}

class _TransactionModalState extends ConsumerState<TransactionModal> {
  static const List<int> _quickAmounts = [50, 100, 200, 500, 1000];

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();

  late entity.TransactionType _type;
  entity.TransactionCategory? _category;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isSaving = false;
  bool _categoryError = false;

  bool get _isExpense => _type == entity.TransactionType.expense;
  bool get _isEditing => widget.existing != null;

  static String _formatAmount(double value) =>
      value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _type = existing.type;
      _category = existing.category;
      _amountController.text = _formatAmount(existing.amount);
      _titleController.text = existing.title;
      _notesController.text = existing.notes ?? '';
      _selectedDate = existing.date;
      _selectedTime = TimeOfDay.fromDateTime(existing.date);
      return;
    }
    _type = widget.initialType;
    final initial = widget.initialCategory;
    if (initial != null && initial.isIncome == (_type == entity.TransactionType.income)) {
      _category = initial;
    }
    if (widget.initialAmount != null && widget.initialAmount! > 0) {
      _amountController.text = _formatAmount(widget.initialAmount!);
    }
    if (widget.initialTitle != null) _titleController.text = widget.initialTitle!;
    if (widget.initialNotes != null) _notesController.text = widget.initialNotes!;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Color get _accent => _isExpense ? context.appColors.expense : context.appColors.income;

  DateTime get _dateTime => DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(now) ? now : _selectedDate,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      helpText: 'Transaction date',
    );
    if (date != null && mounted) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: _selectedTime);
    if (time != null && mounted) setState(() => _selectedTime = time);
  }

  Future<void> _save() async {
    context.unfocus();
    final formValid = _formKey.currentState?.validate() ?? false;
    final categoryMissing = _category == null;
    setState(() => _categoryError = categoryMissing);
    if (!formValid || categoryMissing) return;

    final user = ref.read(authProvider).user;
    if (user == null) {
      AppSnackbar.showError(context, 'Please sign in again to record transactions.');
      return;
    }

    final when = _dateTime;
    if (when.isAfter(DateTime.now().add(const Duration(minutes: 1)))) {
      AppSnackbar.showError(context, 'Transactions cannot be dated in the future.');
      return;
    }

    setState(() => _isSaving = true);
    final amount = double.parse(_amountController.text.trim());
    final existing = widget.existing;
    final tx = entity.Transaction(
      id: existing?.id ?? '',
      userId: user.uid,
      type: _type,
      amount: amount,
      category: _category!,
      title: _titleController.text.trim(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      date: when,
      createdAt: existing?.createdAt,
      source: existing?.source ?? entity.TransactionSource.manual,
      sourceRefId: existing?.sourceRefId,
    );

    final repository = ref.read(dashboardRepositoryProvider);
    final result = existing == null
        ? await repository.addTransaction(tx)
        : await repository.updateTransaction(tx);
    if (!mounted) return;

    await result.fold(
      (failure) async {
        setState(() => _isSaving = false);
        AppSnackbar.showError(context, failure.message);
      },
      (saved) async {
        if (saved.isExpense) {
          // Budget alert: month-to-date before this save plus this expense
          // (minus the previous amount when editing).
          final summary = ref.read(monthSummaryProvider).valueOrNull;
          if (summary != null && summary.range.contains(saved.date)) {
            final previous = existing != null &&
                    existing.isExpense &&
                    summary.range.contains(existing.date)
                ? existing.amount
                : 0.0;
            await ref.read(budgetAlertServiceProvider).evaluate(
                  user: user,
                  monthToDateExpense: summary.expense - previous + saved.amount,
                );
          }
        }
        if (!mounted) return;
        Navigator.of(context).pop(true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final categories = entity.TransactionCategory.forType(_type);
    final accent = _accent;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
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
                _isEditing ? 'Edit Transaction' : 'Record Transaction',
                style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),

              SegmentedButton<entity.TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: entity.TransactionType.expense,
                    label: Text('Expense'),
                    icon: Icon(Icons.arrow_upward_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: entity.TransactionType.income,
                    label: Text('Income'),
                    icon: Icon(Icons.arrow_downward_rounded, size: 18),
                  ),
                ],
                selected: {_type},
                showSelectedIcon: false,
                onSelectionChanged: _isSaving
                    ? null
                    : (selection) => setState(() {
                          _type = selection.first;
                          _category = null;
                          _categoryError = false;
                        }),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected) ? accent : null,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? Colors.white
                        : context.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,7}(\.\d{0,2})?$'))],
                validator: Validators.amount,
                autofocus: true,
                textAlign: TextAlign.center,
                style: context.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: accent,
                ),
                decoration: InputDecoration(
                  prefixText: '₹ ',
                  prefixStyle: context.textTheme.displaySmall?.copyWith(color: accent),
                  hintText: '0',
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  errorStyle: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.error),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _quickAmounts.map((amount) {
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ActionChip(
                        label: Text('+₹$amount'),
                        onPressed: _isSaving
                            ? null
                            : () {
                                final current = double.tryParse(_amountController.text) ?? 0;
                                final next = current + amount;
                                _amountController.text =
                                    next % 1 == 0 ? next.toStringAsFixed(0) : next.toStringAsFixed(2);
                              },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              TextFormField(
                controller: _titleController,
                validator: Validators.required('Please add a short title'),
                textCapitalization: TextCapitalization.sentences,
                maxLength: 60,
                decoration: InputDecoration(
                  labelText: 'Title',
                  hintText: _isExpense ? 'e.g. Lunch at the canteen' : 'e.g. Monthly allowance',
                  counterText: '',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              Row(
                children: [
                  Text('Category', style: context.textTheme.titleSmall),
                  if (_categoryError) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Select a category',
                      style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.error),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((category) {
                  final isSelected = _category == category;
                  return ChoiceChip(
                    avatar: Icon(
                      category.icon,
                      size: 16,
                      color: isSelected ? accent : context.colorScheme.onSurfaceVariant,
                    ),
                    label: Text(category.displayName),
                    selected: isSelected,
                    selectedColor: accent.withValues(alpha: 0.18),
                    side: BorderSide(
                      color: _categoryError && !isSelected
                          ? context.colorScheme.error
                          : context.colorScheme.outlineVariant,
                    ),
                    onSelected: _isSaving
                        ? null
                        : (selected) => setState(() {
                              _category = selected ? category : null;
                              _categoryError = false;
                            }),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.xl),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSaving ? null : _pickDate,
                      icon: const Icon(Icons.calendar_today_rounded, size: 18),
                      label: Text(_selectedDate.relativeDate, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSaving ? null : _pickTime,
                      icon: const Icon(Icons.access_time_rounded, size: 18),
                      label: Text(_selectedTime.format(context), overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              TextFormField(
                controller: _notesController,
                maxLines: 2,
                maxLength: 200,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  counterText: '',
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 52),
                      ),
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.check_rounded),
                      label: Text(_isSaving
                          ? 'Saving…'
                          : _isEditing
                              ? 'Save Changes'
                              : _isExpense
                                  ? 'Save Expense'
                                  : 'Save Income'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared helper so other features (Meals, Campus) can describe the current
/// week consistently with the dashboard.
DateRange currentWeekRange() => FinancialCalculator.weekRange(DateTime.now());
