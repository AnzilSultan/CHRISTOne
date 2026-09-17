import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/home/presentation/widgets/home_card.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/shared/widgets/charts/budget_usage_bar.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Today's breakfast, lunch and dinner from the current week's plan, plus
/// this week's planned-vs-actual food spend when a weekly budget exists.
class TodaysMealsSection extends ConsumerWidget {
  const TodaysMealsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(currentWeekMealPlanProvider);
    final slotsAsync = ref.watch(todaysMealsProvider);
    final comparison = ref.watch(plannedVsActualProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: "Today's meals",
          actionLabel: 'Planner',
          onAction: () => context.goNamed(RouteNames.mealPlanner),
        ),
        const SizedBox(height: AppSpacing.sm),
        planAsync.when(
          loading: () => ShimmerLoading.card(),
          error: (e, _) => HomeCard(
            child: ErrorState(
              error: e,
              compact: true,
              onRetry: () => ref.invalidate(currentWeekMealPlanProvider),
            ),
          ),
          data: (plan) {
            if (plan == null || plan.isEmpty) {
              return HomeCard(
                child: EmptyState(
                  icon: Icons.event_note_outlined,
                  message: 'No meals planned for this week yet. Plan your week to see today\'s '
                      'breakfast, lunch and dinner here.',
                  actionLabel: 'Plan this week',
                  onAction: () => context.goNamed(RouteNames.mealPlanner),
                ),
              );
            }
            final slots = slotsAsync.valueOrNull;
            if (slots == null) return ShimmerLoading.card();
            return HomeCard(
              child: Column(
                children: [
                  for (var i = 0; i < slots.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _SlotRow(slot: slots[i]),
                  ],
                ],
              ),
            );
          },
        ),
        ...comparison.maybeWhen(
          data: (value) => value.hasBudget
              ? [
                  const SizedBox(height: AppSpacing.sm),
                  _PlannedVsActualLine(value: value),
                ]
              : const <Widget>[],
          orElse: () => const <Widget>[],
        ),
      ],
    );
  }
}

class _SlotRow extends StatelessWidget {
  final TodayMealSlot slot;

  const _SlotRow({required this.slot});

  IconData get _icon {
    switch (slot.slot) {
      case MealSlotType.breakfast:
        return Icons.free_breakfast_outlined;
      case MealSlotType.lunch:
        return Icons.lunch_dining_outlined;
      case MealSlotType.dinner:
        return Icons.dinner_dining_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final meal = slot.plannedMeal;
    final muted = context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant);

    return InkWell(
      onTap: meal == null
          ? () => context.goNamed(RouteNames.mealPlanner)
          : () => context.goNamed(RouteNames.mealDetail, pathParameters: {'id': meal.mealId}),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: context.colorScheme.primaryContainer.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, color: context.colorScheme.primary, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${slot.slotName} · ${slot.slot.timeHint}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  if (meal == null)
                    Text(
                      'Not planned',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    )
                  else ...[
                    Text(
                      meal.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(meal.vendorName, maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (meal == null)
              Text(
                'Plan',
                style: context.textTheme.labelLarge?.copyWith(color: context.colorScheme.primary),
              )
            else
              Text(
                meal.price.asCurrency,
                style: context.textTheme.titleSmall?.copyWith(
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlannedVsActualLine extends StatelessWidget {
  final PlannedVsActual value;

  const _PlannedVsActualLine({required this.value});

  @override
  Widget build(BuildContext context) {
    final budget = value.weeklyBudget!;
    final variance = value.variance;
    final varianceColor = variance > 0 ? context.appColors.expense : context.appColors.income;
    final varianceLabel = variance == 0
        ? 'on plan'
        : variance > 0
            ? '${variance.asCurrency} over plan'
            : '${(-variance).asCurrency} under plan';

    return HomeCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'This week: planned ${value.plannedCost.asCurrency} · spent ${value.actualFoodSpend.asCurrency}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                varianceLabel,
                style: context.textTheme.labelSmall?.copyWith(
                  color: varianceColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          BudgetUsageBar(spent: value.actualFoodSpend, budget: budget, height: 6),
        ],
      ),
    );
  }
}
