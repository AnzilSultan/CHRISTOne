import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/services/meal_recommendation_service.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/features/meals/presentation/widgets/diet_indicator.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// "Recommended for you": real picks from the student's dietary preference
/// and the per-meal budget derived from their weekly meal budget.
class RecommendationSection extends ConsumerWidget {
  const RecommendationSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(mealRecommendationsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Recommended for you', padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg)),
        const SizedBox(height: AppSpacing.sm),
        async.when(
          loading: () => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: ShimmerLoading.card(),
          ),
          error: (e, _) => ErrorState(error: e, compact: true, onRetry: () => ref.invalidate(mealsProvider)),
          data: (recs) => recs.hasBudget ? _Picks(recs: recs) : const _NoBudgetCard(),
        ),
      ],
    );
  }
}

class _NoBudgetCard extends StatelessWidget {
  const _NoBudgetCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: context.colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.savings_outlined, color: context.colorScheme.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Set a weekly meal budget to get picks',
                      style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Recommendations are limited to meals that fit your per-meal budget '
                '(weekly budget ÷ ${AppConstants.mealsPerWeek} meals). Add one in your profile.',
                style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: () => context.pushNamed(RouteNames.editProfile),
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Set budget'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Picks extends StatelessWidget {
  final MealRecommendations recs;

  const _Picks({required this.recs});

  @override
  Widget build(BuildContext context) {
    final diet = recs.isJain
        ? 'Jain-friendly'
        : recs.isVegetarian
            ? 'vegetarian'
            : 'veg and non-veg';
    final picks = recs.topPicks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            'Up to ${recs.perMealBudget!.asCurrency} per meal '
            '(${recs.weeklyBudget!.asCurrency} weekly ÷ ${recs.mealsPerWeek} meals) • $diet',
            style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (picks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: context.appColors.info),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Nothing on the menu fits ${recs.perMealBudget!.asCurrency} per meal with your '
                        'preference right now. Raising the weekly budget will widen the picks.',
                        style: context.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              itemCount: picks.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, index) => _PickCard(meal: picks[index], budget: recs.perMealBudget!),
            ),
          ),
      ],
    );
  }
}

class _PickCard extends StatelessWidget {
  final Meal meal;
  final double budget;

  const _PickCard({required this.meal, required this.budget});

  @override
  Widget build(BuildContext context) {
    final under = budget - meal.effectivePrice;
    return SizedBox(
      width: 200,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: context.colorScheme.primary.withValues(alpha: 0.3)),
        ),
        child: InkWell(
          onTap: () => context.pushNamed(RouteNames.mealDetail, pathParameters: {'id': meal.id}),
          child: Padding(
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
                const SizedBox(height: 2),
                Text(
                  meal.vendorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                ),
                const Spacer(),
                Wrap(
                  spacing: 4,
                  children: [
                    for (final type in meal.mealTypes.take(2))
                      Text(
                        type.label,
                        style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.primary),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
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
        ),
      ),
    );
  }
}
