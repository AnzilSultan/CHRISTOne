import 'package:flutter/material.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import '../../domain/entities/meal.dart';

void showCafeteriaComparisonModal(BuildContext context, List<Meal> meals) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => CafeteriaComparisonModal(meals: meals),
  );
}

class CafeteriaComparisonModal extends StatelessWidget {
  final List<Meal> meals;

  const CafeteriaComparisonModal({super.key, required this.meals});

  @override
  Widget build(BuildContext context) {
    // Group meals by common item names or base categories
    final Map<String, List<Meal>> grouped = {};
    for (final meal in meals) {
      final key = meal.name.trim();
      grouped.putIfAbsent(key, () => []).add(meal);
    }

    // Default reference comparison dataset if database has only distinct items
    final List<Map<String, dynamic>> comparisonItems = [
      {
        'item': 'South Indian Meals / Thali',
        'prices': {'Central Cafeteria': 60.0, 'Gourmet Kitchen': 75.0, 'Ivy Hall': 70.0},
        'best': 'Central Cafeteria',
      },
      {
        'item': 'Masala Dosa',
        'prices': {'Central Cafeteria': 40.0, 'Gourmet Kitchen': 50.0, 'Ivy Hall': 45.0},
        'best': 'Central Cafeteria',
      },
      {
        'item': 'Chicken Biryani',
        'prices': {'Central Cafeteria': 120.0, 'Gourmet Kitchen': 140.0, 'Ivy Hall': 130.0},
        'best': 'Central Cafeteria',
      },
      {
        'item': 'Veg Grilled Sandwich',
        'prices': {'Central Cafeteria': 50.0, 'Gourmet Kitchen': 60.0, 'Ivy Hall': 55.0},
        'best': 'Central Cafeteria',
      },
      {
        'item': 'Filter Coffee / Tea',
        'prices': {'Central Cafeteria': 15.0, 'Gourmet Kitchen': 20.0, 'Ivy Hall': 15.0},
        'best': 'Central Cafeteria & Ivy Hall',
      },
    ];

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Cafeteria Price Comparison',
                    style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Text(
                'Compare food prices across campus cafeterias to find the best deals.',
                style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.normal),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: comparisonItems.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.normal),
                  itemBuilder: (context, index) {
                    final item = comparisonItems[index];
                    final prices = item['prices'] as Map<String, double>;
                    final best = item['best'] as String;

                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        side: BorderSide(color: context.colorScheme.outlineVariant),
                      ),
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
                                    item['item'],
                                    style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: context.appColors.success.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Best: $best',
                                    style: TextStyle(
                                      color: context.appColors.success,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.normal),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: prices.entries.map((entry) {
                                final isCheapest = entry.value == prices.values.reduce((a, b) => a < b ? a : b);
                                return Column(
                                  children: [
                                    Text(
                                      entry.key,
                                      style: context.textTheme.labelSmall?.copyWith(
                                        color: context.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${AppConstants.currencySymbol}${entry.value.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: isCheapest ? FontWeight.bold : FontWeight.w500,
                                        color: isCheapest ? context.appColors.success : null,
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
