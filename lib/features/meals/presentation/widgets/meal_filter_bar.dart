import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/services/meal_catalogue_service.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Search field plus the in-memory catalogue filters (meal type, vendor,
/// dietary, healthy, budget-friendly, offers).
class MealFilterBar extends ConsumerStatefulWidget {
  const MealFilterBar({super.key});

  @override
  ConsumerState<MealFilterBar> createState() => _MealFilterBarState();
}

class _MealFilterBarState extends ConsumerState<MealFilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: ref.read(mealSearchQueryProvider));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(mealFiltersProvider);
    final vendors = ref.watch(vendorsProvider).valueOrNull ?? const [];

    // Keep the field in sync when filters are cleared from elsewhere.
    if (filters.search.isEmpty && _searchController.text.isNotEmpty) {
      _searchController.clear();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search meals, vendors or tags',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: filters.search.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(mealSearchQueryProvider.notifier).state = '';
                      },
                    ),
            ),
            onChanged: (v) => ref.read(mealSearchQueryProvider.notifier).state = v,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _ChipRow(
          children: [
            ChoiceChip(
              label: const Text('All'),
              selected: filters.mealType == null,
              onSelected: (_) => ref.read(mealTypeFilterProvider.notifier).state = null,
            ),
            for (final type in MealType.values)
              ChoiceChip(
                label: Text(type.label),
                selected: filters.mealType == type,
                onSelected: (v) => ref.read(mealTypeFilterProvider.notifier).state = v ? type : null,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        _ChipRow(
          children: [
            for (final diet in DietaryFilter.values)
              ChoiceChip(
                avatar: diet == DietaryFilter.all
                    ? null
                    : Icon(
                        Icons.circle,
                        size: 10,
                        color: diet == DietaryFilter.veg ? context.appColors.success : context.appColors.expense,
                      ),
                label: Text(diet.label),
                selected: filters.dietary == diet,
                onSelected: (_) => ref.read(dietaryFilterProvider.notifier).state = diet,
              ),
            FilterChip(
              avatar: const Icon(Icons.favorite_rounded, size: 16),
              label: const Text('Healthy'),
              selected: filters.healthyOnly,
              onSelected: (v) => ref.read(healthyOnlyProvider.notifier).state = v,
            ),
            FilterChip(
              avatar: const Icon(Icons.savings_rounded, size: 16),
              label: const Text('Budget-friendly'),
              selected: filters.budgetFriendlyOnly,
              onSelected: (v) => ref.read(budgetFriendlyOnlyProvider.notifier).state = v,
            ),
            FilterChip(
              avatar: const Icon(Icons.local_offer_rounded, size: 16),
              label: const Text('Offers'),
              selected: filters.offersOnly,
              onSelected: (v) => ref.read(offersOnlyProvider.notifier).state = v,
            ),
          ],
        ),
        if (vendors.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          _ChipRow(
            children: [
              ChoiceChip(
                avatar: const Icon(Icons.storefront_rounded, size: 16),
                label: const Text('All vendors'),
                selected: filters.vendorId == null,
                onSelected: (_) => ref.read(vendorFilterProvider.notifier).state = null,
              ),
              for (final vendor in vendors)
                ChoiceChip(
                  label: Text(vendor.name),
                  selected: filters.vendorId == vendor.id,
                  onSelected: (v) => ref.read(vendorFilterProvider.notifier).state = v ? vendor.id : null,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ChipRow extends StatelessWidget {
  final List<Widget> children;

  const _ChipRow({required this.children});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: children.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, index) => children[index],
      ),
    );
  }
}
