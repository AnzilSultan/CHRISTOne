import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/features/dashboard/presentation/providers/firebase_providers.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/buttons/secondary_button.dart';
import 'package:christone/shared/widgets/cards/gradient_card.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';

class MealPlannerScreen extends ConsumerStatefulWidget {
  const MealPlannerScreen({super.key});

  @override
  ConsumerState<MealPlannerScreen> createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends ConsumerState<MealPlannerScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  // Local working state for the active plan
  Map<String, Map<String, Meal?>> _slotSelections = {};
  bool _isInitialized = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: days.length, vsync: this);
    for (final day in days) {
      _slotSelections[day] = {
        'Breakfast': null,
        'Lunch': null,
        'Dinner': null,
      };
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  double _calculateTotalEstimatedCost() {
    double total = 0.0;
    for (final dayMap in _slotSelections.values) {
      for (final meal in dayMap.values) {
        if (meal != null) {
          total += meal.effectivePrice;
        }
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateStreamProvider);
    final userId = authState.value?.uid;
    final mealsAsync = ref.watch(mealsProvider);
    final budgetAsync = ref.watch(currentBudgetProvider);

    // Initial populate if plan exists
    if (userId != null && !_isInitialized) {
      final planAsync = ref.watch(currentMealPlanProvider(userId));
      planAsync.whenData((plan) {
        final allMeals = mealsAsync.valueOrNull ?? [];
        if (allMeals.isNotEmpty) {
          for (final day in days) {
            final mealIds = plan.dailyMeals[day] ?? [];
            if (mealIds.isNotEmpty) {
              final firstMeal = allMeals.firstWhere((m) => m.id == mealIds.first, orElse: () => allMeals.first);
              _slotSelections[day]!['Lunch'] = firstMeal;
            }
          }
          _isInitialized = true;
        }
      });
    }

    final double weeklyBudget = budgetAsync.when(
      data: (b) => (b.categoryBudgets['Meals'] ?? b.totalBudget * 0.25).toDouble(),
      loading: () => AppConstants.defaultMealBudget.toDouble(),
      error: (_, __) => AppConstants.defaultMealBudget.toDouble(),
    );

    final estimatedCost = _calculateTotalEstimatedCost();
    final remaining = weeklyBudget - estimatedCost;
    final progress = weeklyBudget > 0 ? (estimatedCost / weeklyBudget) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Planner'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: days.map((day) => Tab(text: day)).toList(),
        ),
      ),
      body: Column(
        children: [
          // Budget Summary Card
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: GradientCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.account_balance_wallet, color: Colors.white, size: 28),
                      const SizedBox(width: AppSpacing.sm),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Weekly Meal Budget Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                          Text('Track and control dining expenditure', style: TextStyle(fontSize: 13, color: Colors.white70)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _BudgetStat(label: 'Budget', amount: weeklyBudget, isTotal: true),
                      _BudgetStat(label: 'Planned Cost', amount: estimatedCost, isTotal: false),
                      _BudgetStat(
                        label: 'Remaining',
                        amount: remaining,
                        isTotal: false,
                        color: remaining >= 0 ? Colors.greenAccent : Colors.redAccent,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    backgroundColor: Colors.white24,
                    valueColor: AlwaysStoppedAnimation<Color>(remaining >= 0 ? Colors.greenAccent : Colors.redAccent),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
          ),
          
          // Day Tabs View
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: days.map((day) {
                final daySlots = _slotSelections[day] ?? {};
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    _buildSlotCard(day, 'Breakfast', '7:30 AM - 9:30 AM', daySlots['Breakfast']),
                    const SizedBox(height: AppSpacing.md),
                    _buildSlotCard(day, 'Lunch', '12:00 PM - 2:00 PM', daySlots['Lunch']),
                    const SizedBox(height: AppSpacing.md),
                    _buildSlotCard(day, 'Dinner', '7:00 PM - 9:00 PM', daySlots['Dinner']),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: PrimaryButton(
            text: 'Save Meal Plan',
            isLoading: _isSaving,
            onPressed: () => _saveMealPlan(userId, weeklyBudget),
          ),
        ),
      ),
    );
  }

  Widget _buildSlotCard(String day, String slot, String timeHint, Meal? selectedMeal) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: context.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(slot, style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text(timeHint, style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant)),
                  ],
                ),
                SecondaryButton(
                  text: selectedMeal != null ? 'Change' : 'Add',
                  onPressed: () => _showSelectMealDialog(day, slot),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: selectedMeal != null
                    ? context.colorScheme.primaryContainer.withValues(alpha: 0.3)
                    : context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    selectedMeal != null ? Icons.restaurant_menu : Icons.fastfood_outlined,
                    size: 20,
                    color: context.colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      selectedMeal != null
                          ? '${selectedMeal.name} (${selectedMeal.cafeteria})'
                          : 'No meal added yet',
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontWeight: selectedMeal != null ? FontWeight.bold : FontWeight.normal,
                        color: selectedMeal != null ? context.colorScheme.onSurface : context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (selectedMeal != null) ...[
                    Text(
                      '${AppConstants.currencySymbol}${selectedMeal.effectivePrice.toStringAsFixed(0)}',
                      style: TextStyle(fontWeight: FontWeight.bold, color: context.colorScheme.primary),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 16, color: Colors.grey),
                      onPressed: () {
                        setState(() {
                          _slotSelections[day]![slot] = null;
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSelectMealDialog(String day, String slot) async {
    final meals = ref.read(mealsProvider).valueOrNull ?? [];
    if (meals.isEmpty) {
      AppSnackbar.showError(context, 'No meals available to choose from.');
      return;
    }

    final Meal? chosen = await showDialog<Meal>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Select for $day $slot', style: const TextStyle(fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          height: 350,
          child: ListView.separated(
            itemCount: meals.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, idx) {
              final m = meals[idx];
              return ListTile(
                leading: Icon(
                  m.isVeg ? Icons.circle : Icons.stop,
                  color: m.isVeg ? Colors.green : Colors.red,
                  size: 14,
                ),
                title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${m.cafeteria} • ${m.vendorName}'),
                trailing: Text(
                  '${AppConstants.currencySymbol}${m.effectivePrice.toStringAsFixed(0)}',
                  style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                ),
                onTap: () => Navigator.pop(ctx, m),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        ],
      ),
    );

    if (chosen != null) {
      setState(() {
        _slotSelections[day]![slot] = chosen;
      });
    }
  }

  Future<void> _saveMealPlan(String? userId, double weeklyBudget) async {
    if (userId == null) {
      AppSnackbar.showError(context, 'Please log in to save your meal plan.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final Map<String, List<String>> dailyMap = {};
      for (final day in days) {
        final list = <String>[];
        for (final m in _slotSelections[day]!.values) {
          if (m != null) list.add(m.id);
        }
        dailyMap[day] = list;
      }

      final cost = _calculateTotalEstimatedCost();
      final plan = MealPlan(
        id: '',
        userId: userId,
        weekStartDate: DateTime.now(),
        dailyMeals: dailyMap,
        weeklyBudget: weeklyBudget,
        estimatedCost: cost,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repo = ref.read(mealsRepositoryProvider);
      final result = await repo.saveMealPlan(plan);

      result.fold(
        (failure) => AppSnackbar.showError(context, failure.message),
        (_) {
          ref.invalidate(currentMealPlanProvider(userId));
          AppSnackbar.showSuccess(
            context,
            'Meal plan saved! Estimated weekly cost: ${AppConstants.currencySymbol}${cost.toStringAsFixed(0)}',
          );
        },
      );
    } catch (e) {
      AppSnackbar.showError(context, 'Failed to save meal plan: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class _BudgetStat extends StatelessWidget {
  final String label;
  final double amount;
  final bool isTotal;
  final Color? color;

  const _BudgetStat({
    required this.label,
    required this.amount,
    required this.isTotal,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          '${AppConstants.currencySymbol}${amount.toStringAsFixed(0)}',
          style: TextStyle(
            color: color ?? Colors.white,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            fontSize: isTotal ? 18 : 16,
          ),
        ),
      ],
    );
  }
}
