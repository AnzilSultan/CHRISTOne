import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/inputs/budget_slider.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/info_card.dart';
import '../../../../features/dashboard/presentation/providers/firebase_providers.dart';
import '../../../../features/dashboard/presentation/providers/dashboard_provider.dart';

class BudgetInputScreen extends ConsumerStatefulWidget {
  const BudgetInputScreen({super.key});

  @override
  ConsumerState<BudgetInputScreen> createState() => _BudgetInputScreenState();
}

class _BudgetInputScreenState extends ConsumerState<BudgetInputScreen> {
  double _currentBudget = AppConstants.defaultMealBudget.toDouble();
  final List<double> _suggestions = [500, 1000, 1500, 2000, 3000];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Weekly Budget'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How much do you want to spend on campus food this week?',
              style: context.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xl),
            
            // Current Budget Display
            Center(
              child: Text(
                '${AppConstants.currencySymbol}${_currentBudget.toStringAsFixed(0)}',
                style: context.textTheme.displayMedium?.copyWith(
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            
            // Slider
            BudgetSlider(
              value: _currentBudget,
              min: 500,
              max: 5000,
              divisions: 45,
              onChanged: (value) {
                setState(() {
                  _currentBudget = value;
                });
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            
            // Suggestions
            Text(
              'Suggested Amounts',
              style: context.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _suggestions.map((amount) {
                return ChoiceChip(
                  label: Text('${AppConstants.currencySymbol}${amount.toStringAsFixed(0)}'),
                  selected: _currentBudget == amount,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _currentBudget = amount;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            
            const SizedBox(height: AppSpacing.xxl),
            
            // Tips
            Text(
              'Money Saving Tips',
              style: context.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            InfoCard(
              title: 'Opt for Monthly Mess',
              value: '',
              subtitle: 'Subscribing to a monthly mess plan can save you up to 30% compared to buying daily meals.',
              icon: Icons.savings,
              iconColor: context.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.sm),
            InfoCard(
              title: 'Check Daily Offers',
              value: '',
              subtitle: 'Keep an eye on the Deals section for discounted meals towards the end of the day.',
              icon: Icons.local_offer,
              iconColor: context.appColors.success,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: PrimaryButton(
            text: 'Save Budget',
            onPressed: () async {
              final budgetOpt = ref.read(currentBudgetProvider).value;
              if (budgetOpt != null) {
                final newBudget = budgetOpt.copyWith(
                  categoryBudgets: {
                    ...budgetOpt.categoryBudgets,
                    'Meals': _currentBudget,
                  },
                );
                await ref.read(dashboardRepositoryProvider).saveBudget(newBudget);
              }
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
        ),
      ),
    );
  }
}
