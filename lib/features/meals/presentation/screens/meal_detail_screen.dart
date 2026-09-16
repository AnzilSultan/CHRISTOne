import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';

class MealDetailScreen extends ConsumerStatefulWidget {
  final String mealId;

  const MealDetailScreen({super.key, required this.mealId});

  @override
  ConsumerState<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends ConsumerState<MealDetailScreen> {
  bool _isAdding = false;

  @override
  Widget build(BuildContext context) {
    final mealAsync = ref.watch(mealDetailProvider(widget.mealId));
    final user = ref.watch(authProvider).user;

    return Scaffold(
      body: mealAsync.when(
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (error, _) => Scaffold(
          appBar: AppBar(title: const Text('Meal Details')),
          body: Center(child: Text('Error loading meal: $error')),
        ),
        data: (meal) {
          final hasDiscount = meal.discountedPrice != null && meal.discountedPrice! < meal.price;
          final percentOff = hasDiscount && meal.price > 0
              ? (((meal.price - meal.discountedPrice!) / meal.price) * 100).toInt()
              : 0;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: meal.imageUrl != null
                      ? Image.network(meal.imageUrl!, fit: BoxFit.cover)
                      : Container(
                          color: context.colorScheme.primaryContainer,
                          child: Center(
                            child: Icon(Icons.fastfood, size: 80, color: context.colorScheme.primary),
                          ),
                        ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              meal.name,
                              style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          if (hasDiscount)
                            StatusBadge(
                              label: '$percentOff% OFF',
                              status: BadgeStatus.accepted,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${meal.cafeteria} • ${meal.vendorName} (${meal.vendorLocation})',
                        style: context.textTheme.titleMedium?.copyWith(color: context.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Dietary & Health Badges
                      Row(
                        children: [
                          Chip(
                            avatar: Icon(
                              meal.isVeg ? Icons.circle : Icons.stop,
                              color: meal.isVeg ? Colors.green : Colors.red,
                              size: 14,
                            ),
                            label: Text(meal.isVeg ? 'Vegetarian' : 'Non-Vegetarian'),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          if (meal.isHealthyOption)
                            Chip(
                              avatar: const Icon(Icons.eco, color: Colors.green, size: 16),
                              label: const Text('Healthy Option'),
                              backgroundColor: Colors.green.shade50,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      
                      // Price and Rating Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              if (hasDiscount) ...[
                                Text(
                                  '${AppConstants.currencySymbol}${meal.price.toStringAsFixed(0)}',
                                  style: context.textTheme.titleMedium?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    color: context.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                              ],
                              Text(
                                '${AppConstants.currencySymbol}${meal.effectivePrice.toStringAsFixed(0)}',
                                style: context.textTheme.headlineSmall?.copyWith(
                                  color: context.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 24),
                              const SizedBox(width: 4),
                              Text(
                                '${meal.rating.toStringAsFixed(1)} (${meal.ratingCount} reviews)',
                                style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppSpacing.lg),
                      
                      Text(
                        'Description',
                        style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        meal.description,
                        style: context.textTheme.bodyLarge,
                      ),
                      
                      const SizedBox(height: AppSpacing.lg),
                      
                      Text(
                        'Tags',
                        style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: meal.tags.map((tag) => Chip(
                          label: Text(tag.toUpperCase()),
                          backgroundColor: context.colorScheme.surfaceContainerHighest,
                        )).toList(),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: mealAsync.whenData((meal) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: PrimaryButton(
              text: 'Add to Meal Plan',
              isLoading: _isAdding,
              onPressed: () => _showAddToPlanDialog(context, meal, user?.uid),
            ),
          ),
        );
      }).valueOrNull,
    );
  }

  Future<void> _showAddToPlanDialog(BuildContext context, dynamic meal, String? userId) async {
    if (userId == null) {
      AppSnackbar.showError(context, 'Please log in to add meals to your planner');
      return;
    }

    String selectedDay = 'Mon';
    String selectedSlot = 'Lunch';
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final slots = ['Breakfast', 'Lunch', 'Dinner'];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) {
          return AlertDialog(
            title: Text('Add to Meal Plan', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select Day:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                DropdownButton<String>(
                  value: selectedDay,
                  isExpanded: true,
                  items: days.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                  onChanged: (val) {
                    if (val != null) setDlgState(() => selectedDay = val);
                  },
                ),
                const SizedBox(height: 16),
                Text('Select Meal Slot:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                DropdownButton<String>(
                  value: selectedSlot,
                  isExpanded: true,
                  items: slots.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (val) {
                    if (val != null) setDlgState(() => selectedSlot = val);
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'Item Cost: ${AppConstants.currencySymbol}${meal.effectivePrice.toStringAsFixed(0)}',
                  style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add to Plan')),
            ],
          );
        },
      ),
    );

    if (confirmed == true) {
      setState(() => _isAdding = true);
      try {
        final repo = ref.read(mealsRepositoryProvider);
        final existingPlanResult = await repo.getCurrentMealPlan(userId);
        
        MealPlan plan;
        if (existingPlanResult.isRight()) {
          plan = existingPlanResult.getOrElse(() => throw Exception());
        } else {
          plan = MealPlan(
            id: '',
            userId: userId,
            weekStartDate: DateTime.now(),
            dailyMeals: {},
            weeklyBudget: AppConstants.defaultMealBudget.toDouble(),
            estimatedCost: 0.0,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
        }

        final updatedDailyMeals = Map<String, List<String>>.from(plan.dailyMeals);
        final currentMealsForDay = List<String>.from(updatedDailyMeals[selectedDay] ?? []);
        currentMealsForDay.add(meal.id);
        updatedDailyMeals[selectedDay] = currentMealsForDay;

        final newEstimatedCost = plan.estimatedCost + meal.effectivePrice;

        final updatedPlan = plan.copyWith(
          dailyMeals: updatedDailyMeals,
          estimatedCost: newEstimatedCost,
          updatedAt: DateTime.now(),
        );

        await repo.saveMealPlan(updatedPlan);
        ref.invalidate(currentMealPlanProvider(userId));

        if (mounted) {
          AppSnackbar.showSuccess(
            context,
            '${meal.name} added to $selectedDay $selectedSlot! Total estimated cost: ${AppConstants.currencySymbol}${newEstimatedCost.toStringAsFixed(0)}',
          );
        }
      } catch (e) {
        if (mounted) {
          AppSnackbar.showError(context, 'Failed to update meal plan: $e');
        }
      } finally {
        if (mounted) setState(() => _isAdding = false);
      }
    }
  }
}
