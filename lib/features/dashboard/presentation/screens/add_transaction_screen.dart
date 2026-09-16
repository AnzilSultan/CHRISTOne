import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';
import 'package:christone/shared/widgets/inputs/app_dropdown.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/core/utils/validators.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';

import '../../domain/entities/transaction.dart' as entity;
import '../providers/dashboard_provider.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  entity.TransactionType _type = entity.TransactionType.expense;
  entity.TransactionCategory _category = entity.TransactionCategory.food;
  DateTime _date = DateTime.now();
  bool _isLoading = false;

  final List<entity.TransactionCategory> _expenseCategories = entity.TransactionCategory.values
      .where((c) => c != entity.TransactionCategory.income)
      .toList();

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _date) {
      setState(() {
        _date = picked;
      });
    }
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;
    
    final user = ref.read(authProvider).user;
    if (user == null) {
      if (mounted) AppSnackbar.showError(context, 'You must be logged in');
      return;
    }

    setState(() => _isLoading = true);

    final amount = double.tryParse(_amountController.text) ?? 0.0;
    
    final transaction = entity.Transaction(
      id: '', // Will be assigned by Firestore
      userId: user.uid,
      title: _titleController.text.trim(),
      amount: amount,
      date: _date,
      category: _type == entity.TransactionType.income ? entity.TransactionCategory.income : _category,
      type: _type,
      note: _noteController.text.isNotEmpty ? _noteController.text.trim() : null,
      createdAt: DateTime.now(),
    );

    try {
      final repository = ref.read(dashboardRepositoryProvider);
      final result = await repository.addTransaction(transaction);
      
      if (mounted) {
        setState(() => _isLoading = false);
        result.fold(
          (failure) => AppSnackbar.showError(context, failure.message),
          (success) {
            AppSnackbar.showSuccess(context, 'Transaction added');
            Navigator.of(context).pop();
          }
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppSnackbar.showError(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Transaction'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<entity.TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: entity.TransactionType.expense,
                    label: Text('Expense'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                  ButtonSegment(
                    value: entity.TransactionType.income,
                    label: Text('Income'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (Set<entity.TransactionType> newSelection) {
                  setState(() {
                    _type = newSelection.first;
                    if (_type == entity.TransactionType.income) {
                      _category = entity.TransactionCategory.income;
                    } else if (_category == entity.TransactionCategory.income) {
                      _category = entity.TransactionCategory.food;
                    }
                  });
                },
                style: const ButtonStyle(
                  visualDensity: VisualDensity.standard,
                ),
              ),
              const SizedBox(height: 24),
              
              AppTextField(
                controller: _titleController,
                label: 'Title',
                hint: 'What was this for?',
                validator: Validators.required('Title is required'),
              ),
              const SizedBox(height: 16),
              
              AppTextField(
                controller: _amountController,
                label: 'Amount',
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: Icons.currency_rupee,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Amount is required';
                  if (double.tryParse(val) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              if (_type == entity.TransactionType.expense) ...[
                AppDropdown<entity.TransactionCategory>(
                  value: _category,
                  label: 'Category',
                  items: _expenseCategories
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Row(
                              children: [
                                Icon(c.icon, color: c.categoryColor(context), size: 20),
                                const SizedBox(width: 10),
                                Text(c.displayName),
                              ],
                            ),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _category = val);
                  },
                ),
                const SizedBox(height: 16),
              ],
              
              InkWell(
                onTap: _selectDate,
                child: IgnorePointer(
                  child: AppTextField(
                    controller: TextEditingController(text: _date.formatted),
                    label: 'Date',
                    enabled: false,
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              AppTextField(
                controller: _noteController,
                label: 'Note (Optional)',
                hint: 'Any extra details...',
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              
              PrimaryButton(
                text: 'Save Transaction',
                isLoading: _isLoading,
                onPressed: _saveTransaction,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
