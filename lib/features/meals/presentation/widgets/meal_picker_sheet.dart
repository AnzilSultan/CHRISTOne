import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:christone/features/meals/domain/services/meal_catalogue_service.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/features/meals/presentation/widgets/diet_indicator.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lets the student pick an available meal from the catalogue for a planner
/// slot. Resolves to the chosen meal or null when dismissed.
Future<Meal?> showMealPickerSheet(
  BuildContext context, {
  required MealSlotType slot,
  double? perMealBudget,
}) {
  return showModalBottomSheet<Meal>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => _MealPickerSheet(
        slot: slot,
        perMealBudget: perMealBudget,
        scrollController: controller,
      ),
    ),
  );
}

class _MealPickerSheet extends ConsumerStatefulWidget {
  final MealSlotType slot;
  final double? perMealBudget;
  final ScrollController scrollController;

  const _MealPickerSheet({
    required this.slot,
    required this.perMealBudget,
    required this.scrollController,
  });

  @override
  ConsumerState<_MealPickerSheet> createState() => _MealPickerSheetState();
}

class _MealPickerSheetState extends ConsumerState<_MealPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _slotTypeOnly = true;
  bool _withinBudgetOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Meal> _filter(List<Meal> meals) {
    final filters = MealFilters(
      search: _query,
      mealType: _slotTypeOnly ? widget.slot.mealType : null,
    );
    final budget = widget.perMealBudget;
    return filters
        .apply(meals)
        .where((m) => m.isAvailable)
        .where((m) => !_withinBudgetOnly || budget == null || m.effectivePrice <= budget)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final mealsAsync = ref.watch(mealsProvider);
    final budget = widget.perMealBudget;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pick a ${widget.slot.label.toLowerCase()}',
                style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _searchController,
                autofocus: false,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search meals or vendors',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: Text('${widget.slot.label} items'),
                      selected: _slotTypeOnly,
                      onSelected: (v) => setState(() => _slotTypeOnly = v),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    if (budget != null)
                      FilterChip(
                        avatar: const Icon(Icons.savings_rounded, size: 16),
                        label: Text('Within ${budget.asCurrency}/meal'),
                        selected: _withinBudgetOnly,
                        onSelected: (v) => setState(() => _withinBudgetOnly = v),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: mealsAsync.when(
            loading: () => Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: ShimmerLoading.list()),
            error: (e, _) => ErrorState(error: e, onRetry: () => ref.invalidate(mealsProvider)),
            data: (meals) {
              final items = _filter(meals);
              if (items.isEmpty) {
                return const EmptyState(
                  icon: Icons.no_meals_rounded,
                  title: 'No meals match',
                  message: 'Try a different search or turn off a filter.',
                );
              }
              return ListView.builder(
                controller: widget.scrollController,
                padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.sm, AppSpacing.xxl),
                itemCount: items.length,
                itemBuilder: (_, index) {
                  final meal = items[index];
                  final overBudget = budget != null && meal.effectivePrice > budget;
                  return ListTile(
                    leading: VegIndicator(isVeg: meal.isVeg),
                    title: Text(meal.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      '${meal.vendorName} • ${meal.vendorLocation}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        MealPriceLabel(meal: meal),
                        if (overBudget)
                          Text(
                            'over budget',
                            style: context.textTheme.labelSmall?.copyWith(color: context.appColors.warning),
                          ),
                      ],
                    ),
                    onTap: () => Navigator.of(context).pop(meal),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
