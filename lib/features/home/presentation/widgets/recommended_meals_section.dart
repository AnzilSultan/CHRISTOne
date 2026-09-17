import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/home/presentation/widgets/home_card.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/services/meal_recommendation_service.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/features/meals/presentation/widgets/diet_indicator.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Up to three picks from the Meals recommendation engine (diet preference
/// and per-meal budget), each opening the meal's detail page.
class RecommendedMealsSection extends ConsumerWidget {
  static const int maxPicks = 3;

  const RecommendedMealsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommendations = ref.watch(mealRecommendationsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Recommended for you',
          actionLabel: 'See all',
          onAction: () => context.go('/meals'),
        ),
        const SizedBox(height: AppSpacing.sm),
        recommendations.when(
          loading: () => ShimmerLoading.card(),
          error: (e, _) => HomeCard(
            child: ErrorState(
              error: e,
              compact: true,
              onRetry: () {
                ref.invalidate(mealsProvider);
                ref.invalidate(combosProvider);
              },
            ),
          ),
          data: (recs) {
            if (!recs.hasBudget) {
              return HomeCard(
                child: EmptyState(
                  icon: Icons.savings_outlined,
                  message: 'Set a weekly meal budget and CHRISTOne will pick meals that fit '
                      'your preference and price range.',
                  actionLabel: 'Set budget',
                  onAction: () => context.pushNamed(RouteNames.settings),
                ),
              );
            }
            final picks = recs.topPicks.take(maxPicks).toList(growable: false);
            if (picks.isEmpty) {
              return HomeCard(
                child: EmptyState(
                  icon: Icons.no_meals_outlined,
                  message: 'Nothing on the menu fits ${recs.perMealBudget!.asCurrency} per meal '
                      'with your preference right now. Raising your weekly budget widens the picks.',
                  actionLabel: 'Adjust budget',
                  onAction: () => context.pushNamed(RouteNames.settings),
                ),
              );
            }
            return SizedBox(
              height: 128,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: picks.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                itemBuilder: (_, index) => _PickCard(meal: picks[index], recs: recs),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _PickCard extends StatelessWidget {
  final Meal meal;
  final MealRecommendations recs;

  const _PickCard({required this.meal, required this.recs});

  @override
  Widget build(BuildContext context) {
    final under = recs.perMealBudget! - meal.effectivePrice;
    final type = meal.mealTypes.isEmpty ? null : meal.mealTypes.first;

    return SizedBox(
      width: 196,
      child: HomeCard(
        onTap: () => context.goNamed(RouteNames.mealDetail, pathParameters: {'id': meal.id}),
        padding: const EdgeInsets.all(AppSpacing.md),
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
                    style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              meal.vendorName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
            const Spacer(),
            if (type != null)
              Text(
                type.label,
                style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.primary),
              ),
            const SizedBox(height: AppSpacing.xxs),
            Row(
              children: [
                MealPriceLabel(meal: meal),
                const Spacer(),
                Flexible(
                  child: Text(
                    under > 0 ? '${under.asCurrency} under' : 'on budget',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.appColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
