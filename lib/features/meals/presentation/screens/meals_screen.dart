import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/config/router/route_names.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/services/meal_recommendation_service.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/features/meals/presentation/widgets/cafeteria_comparison_modal.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';

class MealsScreen extends ConsumerWidget {
  const MealsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredMealsAsync = ref.watch(filteredMealsProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final selectedPreference = ref.watch(selectedFoodPreferenceProvider);
    final healthyOnly = ref.watch(healthyFilterProvider);
    final selectedBudget = ref.watch(selectedBudgetComboProvider);
    final recommendedCombos = ref.watch(recommendedCombosProvider);
    
    final categories = ['All', 'Breakfast', 'Lunch', 'Dinner', 'Snack', 'Beverage'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Dining'),
        actions: [
          IconButton(
            icon: const Icon(Icons.compare_arrows_rounded),
            tooltip: 'Compare Cafeterias',
            onPressed: () {
              final meals = ref.read(mealsProvider).valueOrNull ?? [];
              showCafeteriaComparisonModal(context, meals);
            },
          ),
          IconButton(
            icon: const Icon(Icons.local_offer_outlined),
            tooltip: 'Deals & Offers',
            onPressed: () => context.pushNamed(RouteNames.offers),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            child: AppTextField(
              label: 'Search',
              hint: 'Search meals or cafeterias...',
              prefixIcon: Icons.search,
              onChanged: (value) {
                ref.read(mealSearchProvider.notifier).state = value;
              },
            ),
          ).animate().fadeIn(duration: AppAnimations.fast),
          
          // Category Chips
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = selectedCategory == category || (selectedCategory == null && category == 'All');
                
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (category == 'All') {
                        ref.read(selectedCategoryProvider.notifier).state = null;
                      } else {
                        ref.read(selectedCategoryProvider.notifier).state = category;
                      }
                    },
                    selectedColor: context.colorScheme.primary.withValues(alpha: 0.2),
                    checkmarkColor: context.colorScheme.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? context.colorScheme.primary : context.colorScheme.onSurface,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),

          // Preference & Healthy Filter Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
            child: Row(
              children: [
                // Veg / Non-Veg Chips
                ...['All', 'Veg', 'NonVeg'].map((pref) {
                  final isSel = selectedPreference == pref;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: ChoiceChip(
                      label: Text(pref == 'NonVeg' ? 'Non-Veg' : pref),
                      selected: isSel,
                      avatar: pref == 'Veg'
                          ? const Icon(Icons.circle, color: Colors.green, size: 12)
                          : (pref == 'NonVeg' ? const Icon(Icons.stop, color: Colors.red, size: 12) : null),
                      onSelected: (selected) {
                        if (selected) {
                          ref.read(selectedFoodPreferenceProvider.notifier).state = pref;
                        }
                      },
                    ),
                  );
                }),
                const Spacer(),
                // Healthy Only Toggle
                FilterChip(
                  avatar: Icon(
                    Icons.eco,
                    size: 16,
                    color: healthyOnly ? Colors.white : Colors.green,
                  ),
                  label: const Text('Healthy'),
                  selected: healthyOnly,
                  selectedColor: Colors.green,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: healthyOnly ? Colors.white : context.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (val) {
                    ref.read(healthyFilterProvider.notifier).state = val;
                  },
                ),
              ],
            ),
          ),

          // Budget Combo Recommendations Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
            color: context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, size: 18, color: context.colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  'Combos:',
                  style: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildBudgetChip(context, ref, 'All', null, selectedBudget == null),
                        _buildBudgetChip(context, ref, 'Under ₹100', 100.0, selectedBudget == 100.0),
                        _buildBudgetChip(context, ref, 'Under ₹150', 150.0, selectedBudget == 150.0),
                        _buildBudgetChip(context, ref, 'Under ₹200', 200.0, selectedBudget == 200.0),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // If budget combo is selected, show recommendation banner/carousel
          if (selectedBudget != null) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 8, AppSpacing.md, 4),
              color: context.colorScheme.primaryContainer.withValues(alpha: 0.15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recommended Combos (Budget: ${AppConstants.currencySymbol}${selectedBudget.toStringAsFixed(0)})',
                        style: context.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colorScheme.primary,
                        ),
                      ),
                      Text(
                        '${recommendedCombos.length} found',
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (recommendedCombos.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Text('No combos found within this budget and preference.'),
                    )
                  else
                    SizedBox(
                      height: 85,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: recommendedCombos.length,
                        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                        itemBuilder: (context, idx) {
                          final combo = recommendedCombos[idx];
                          return _buildComboCard(context, combo);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
          
          const SizedBox(height: 4),
          
          // Meals List
          Expanded(
            child: filteredMealsAsync.when(
              loading: () => ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: 5,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: ShimmerLoading.card(),
                ),
              ),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (meals) {
                if (meals.isEmpty) {
                  return const EmptyState(
                    icon: Icons.fastfood_outlined,
                    title: 'No meals found',
                    message: 'Try adjusting your search or preference filter.',
                  );
                }
                
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: meals.length,
                  itemBuilder: (context, index) {
                    final meal = meals[index];
                    return _MealCard(meal: meal)
                        .animate()
                        .fadeIn(delay: Duration(milliseconds: 30 * index), duration: AppAnimations.normal)
                        .slideY(begin: 0.05, curve: AppAnimations.defaultCurve);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.pushNamed(RouteNames.mealPlanner);
        },
        icon: const Icon(Icons.calendar_month),
        label: const Text('Meal Planner'),
      ).animate().scale(delay: AppAnimations.normal, duration: AppAnimations.normal, curve: AppAnimations.emphasizedCurve),
    );
  }

  Widget _buildBudgetChip(BuildContext context, WidgetRef ref, String label, double? amount, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: FilterChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: isSelected,
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        onSelected: (selected) {
          ref.read(selectedBudgetComboProvider.notifier).state = amount;
        },
      ),
    );
  }

  Widget _buildComboCard(BuildContext context, MealCombo combo) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.normal),
        border: Border.all(color: context.colorScheme.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  combo.title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                combo.isVeg ? Icons.circle : Icons.stop,
                color: combo.isVeg ? Colors.green : Colors.red,
                size: 12,
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            combo.cafeteria,
            style: TextStyle(fontSize: 11, color: context.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                '${AppConstants.currencySymbol}${combo.totalPrice.toStringAsFixed(0)}',
                style: TextStyle(
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              if (combo.savings > 0) ...[
                const SizedBox(width: 8),
                Text(
                  'Save ${AppConstants.currencySymbol}${combo.savings.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: context.appColors.success,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  final Meal meal;
  
  const _MealCard({required this.meal});

  @override
  Widget build(BuildContext context) {
    final hasDiscount = meal.discountedPrice != null;
    
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: InkWell(
        onTap: () {
          context.pushNamed(
            RouteNames.mealDetail,
            pathParameters: {'id': meal.id},
          );
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Placeholder
            Container(
              width: 110,
              height: 110,
              color: context.colorScheme.primary.withValues(alpha: 0.1),
              child: meal.imageUrl != null
                  ? Image.network(meal.imageUrl!, fit: BoxFit.cover)
                  : Icon(Icons.fastfood, color: context.colorScheme.primary, size: 44),
            ),
            
            // Content
            Expanded(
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
                            style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Row(
                          children: [
                            if (meal.isHealthyOption)
                              const Padding(
                                padding: EdgeInsets.only(right: 4.0),
                                child: Icon(Icons.eco, color: Colors.green, size: 16),
                              ),
                            Icon(
                              meal.isVeg ? Icons.circle : Icons.stop,
                              color: meal.isVeg ? Colors.green : Colors.red,
                              size: 16,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${meal.cafeteria} • ${meal.vendorName}',
                      style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              meal.rating.toStringAsFixed(1),
                              style: context.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            if (hasDiscount) ...[
                              Text(
                                '${AppConstants.currencySymbol}${meal.price.toStringAsFixed(0)}',
                                style: context.textTheme.bodyMedium?.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                  color: context.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                            ],
                            Text(
                              '${AppConstants.currencySymbol}${meal.effectivePrice.toStringAsFixed(0)}',
                              style: context.textTheme.titleMedium?.copyWith(
                                color: context.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
