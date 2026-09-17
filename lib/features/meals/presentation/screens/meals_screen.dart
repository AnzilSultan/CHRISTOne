import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/features/meals/presentation/widgets/combo_card.dart';
import 'package:christone/features/meals/presentation/widgets/meal_card.dart';
import 'package:christone/features/meals/presentation/widgets/meal_filter_bar.dart';
import 'package:christone/features/meals/presentation/widgets/price_comparison_sheet.dart';
import 'package:christone/features/meals/presentation/widgets/recommendation_section.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MealsScreen extends ConsumerWidget {
  const MealsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredMeals = ref.watch(filteredMealsProvider);
    final filters = ref.watch(mealFiltersProvider);
    final comparisons = ref.watch(priceComparisonProvider).valueOrNull ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Dining'),
        actions: [
          IconButton(
            tooltip: 'Compare prices',
            icon: const Icon(Icons.compare_arrows_rounded),
            onPressed: () => showPriceComparisonSheet(context),
          ),
          IconButton(
            tooltip: 'Offers',
            icon: const Icon(Icons.local_offer_outlined),
            onPressed: () => context.pushNamed(RouteNames.offers),
          ),
          IconButton(
            tooltip: 'Meal planner',
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => context.pushNamed(RouteNames.mealPlanner),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(mealsProvider);
            ref.invalidate(vendorsProvider);
            ref.invalidate(combosProvider);
          },
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
              const SliverToBoxAdapter(child: MealFilterBar()),
              if (!filters.isActive) ...[
                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
                SliverToBoxAdapter(
                  child: const RecommendationSection().animate().fadeIn(duration: AppAnimations.normal),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
                SliverToBoxAdapter(child: _PlannerLinkCard(comparisonCount: comparisons.length)),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
              const SliverToBoxAdapter(child: _CombosSection()),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: filters.isActive ? 'Matching meals' : 'All meals',
                  actionLabel: filters.isActive ? 'Clear filters' : null,
                  onAction: filters.isActive ? () => clearMealFilters(ref) : null,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
              filteredMeals.when(
                loading: () => SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  sliver: SliverToBoxAdapter(child: ShimmerLoading.list(count: 4)),
                ),
                error: (e, _) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorState(error: e, onRetry: () => ref.invalidate(mealsProvider)),
                ),
                data: (meals) {
                  if (meals.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.no_meals_rounded,
                        title: filters.isActive ? 'No meals match' : 'Menu is empty',
                        message: filters.isActive
                            ? 'Try a different search or clear a filter.'
                            : 'No meals have been published yet. Check back soon.',
                        actionLabel: filters.isActive ? 'Clear filters' : null,
                        onAction: filters.isActive ? () => clearMealFilters(ref) : null,
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxxl),
                    sliver: SliverList.builder(
                      itemCount: meals.length,
                      itemBuilder: (_, index) => MealCard(meal: meals[index])
                          .animate()
                          .fadeIn(delay: Duration(milliseconds: 25 * (index % 10)), duration: AppAnimations.normal)
                          .slideY(begin: 0.05, curve: AppAnimations.entranceCurve),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlannerLinkCard extends ConsumerWidget {
  final int comparisonCount;

  const _PlannerLinkCard({required this.comparisonCount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(currentWeekMealPlanProvider).valueOrNull;
    final filled = plan?.slotsFilled ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: _QuickCard(
              icon: Icons.calendar_month_rounded,
              title: 'Meal planner',
              subtitle: filled == 0 ? 'Plan this week' : '$filled of 21 slots planned',
              onTap: () => context.pushNamed(RouteNames.mealPlanner),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _QuickCard(
              icon: Icons.compare_arrows_rounded,
              title: 'Compare prices',
              subtitle: comparisonCount == 0 ? 'Across vendors' : '$comparisonCount dishes at 2+ vendors',
              onTap: () => showPriceComparisonSheet(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickCard({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: context.colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(icon, color: context.colorScheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CombosSection extends ConsumerWidget {
  const _CombosSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Combo deals', padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg)),
        const SizedBox(height: AppSpacing.sm),
        ref.watch(filteredCombosProvider).when(
              loading: () => Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: ShimmerLoading.card(),
              ),
              error: (e, _) => ErrorState(error: e, compact: true, onRetry: () => ref.invalidate(combosProvider)),
              data: (items) {
                if (items.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: Text(
                      'No combos match the current filters.',
                      style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                    ),
                  );
                }
                return SizedBox(
                  height: 150,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (_, index) {
                      final combo = items[index];
                      return ComboCard(
                        combo: combo,
                        onTap: () => showComboDetailsSheet(
                          context,
                          combo,
                          onOpenMeal: (id) => context.pushNamed(RouteNames.mealDetail, pathParameters: {'id': id}),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      ],
    );
  }
}
