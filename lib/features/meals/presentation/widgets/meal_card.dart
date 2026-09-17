import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/presentation/widgets/diet_indicator.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Catalogue row: opens the detail screen by default. Unavailable meals are
/// dimmed and labelled but still tappable so students can read about them.
class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback? onTap;
  final Widget? trailing;

  const MealCard({super.key, required this.meal, this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    final muted = !meal.isAvailable;
    return Opacity(
      opacity: muted ? 0.6 : 1,
      child: Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap ??
              () => context.pushNamed(RouteNames.mealDetail, pathParameters: {'id': meal.id}),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MealThumbnail(meal: meal),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          VegIndicator(isVeg: meal.isVeg),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              meal.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${meal.vendorName} • ${meal.vendorLocation}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Icon(Icons.star_rounded, size: 16, color: context.appColors.warning),
                          const SizedBox(width: 2),
                          Text(
                            meal.ratingCount > 0 ? meal.rating.toStringAsFixed(1) : 'New',
                            style: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          if (meal.isHealthy) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Icon(Icons.favorite_rounded, size: 14, color: context.appColors.info),
                          ],
                          if (meal.isBudgetFriendly) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Icon(Icons.savings_rounded, size: 14, color: context.appColors.income),
                          ],
                          const Spacer(),
                          if (muted)
                            Text(
                              'Unavailable',
                              style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.error),
                            )
                          else
                            MealPriceLabel(meal: meal),
                        ],
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: AppSpacing.sm), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MealThumbnail extends StatelessWidget {
  final Meal meal;

  const _MealThumbnail({required this.meal});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: context.colorScheme.primaryContainer.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(_iconFor(meal), color: context.colorScheme.primary, size: 30),
        ),
        if (meal.hasOffer)
          Positioned(
            top: -6,
            left: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: context.appColors.warning,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '-${meal.discountPercent}%',
                style: context.textTheme.labelSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    );
  }

  static IconData _iconFor(Meal meal) {
    if (meal.servesAt(MealType.beverage)) return Icons.local_cafe_rounded;
    if (meal.servesAt(MealType.snack) && !meal.isMainCourse) return Icons.bakery_dining_rounded;
    if (meal.servesAt(MealType.breakfast) && !meal.servesAt(MealType.lunch)) return Icons.free_breakfast_rounded;
    if (meal.servesAt(MealType.dinner) && !meal.servesAt(MealType.lunch)) return Icons.dinner_dining_rounded;
    return Icons.lunch_dining_rounded;
  }
}
