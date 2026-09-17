import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/entities/vendor.dart';
import 'package:christone/features/meals/domain/services/meal_catalogue_service.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/features/meals/presentation/widgets/add_to_plan_sheet.dart';
import 'package:christone/features/meals/presentation/widgets/diet_indicator.dart';
import 'package:christone/features/meals/presentation/widgets/meal_card.dart';
import 'package:christone/features/meals/presentation/widgets/price_comparison_sheet.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/buttons/secondary_button.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:christone/shared/widgets/modals/transaction_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MealDetailScreen extends ConsumerWidget {
  final String mealId;

  const MealDetailScreen({super.key, required this.mealId});

  Future<void> _logAsExpense(BuildContext context, Meal meal) async {
    final saved = await showTransactionModal(
      context,
      initialType: TransactionType.expense,
      initialCategory: TransactionCategory.food,
      initialAmount: meal.effectivePrice,
      initialTitle: '${meal.name} at ${meal.vendorName}',
    );
    if (!context.mounted || !saved) return;
    AppSnackbar.showSuccess(context, '${meal.effectivePrice.asCurrency} logged under Food.');
  }

  Future<void> _addToPlan(BuildContext context, Meal meal) async {
    final saved = await showAddToPlanSheet(context, meal);
    if (!context.mounted || !saved) return;
    AppSnackbar.showSuccess(context, '${meal.name} added to your meal plan.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealAsync = ref.watch(mealDetailProvider(mealId));

    return Scaffold(
      appBar: AppBar(title: const Text('Meal details')),
      body: SafeArea(
        child: mealAsync.when(
          loading: () => Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ShimmerLoading.detail(),
          ),
          error: (e, _) => ErrorState(error: e, onRetry: () => ref.invalidate(mealDetailProvider(mealId))),
          data: (meal) => _MealDetailBody(meal: meal),
        ),
      ),
      bottomNavigationBar: mealAsync.valueOrNull == null
          ? null
          : _ActionBar(
              meal: mealAsync.value!,
              onLogExpense: () => _logAsExpense(context, mealAsync.value!),
              onAddToPlan: () => _addToPlan(context, mealAsync.value!),
            ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  final Meal meal;
  final VoidCallback onLogExpense;
  final VoidCallback onAddToPlan;

  const _ActionBar({required this.meal, required this.onLogExpense, required this.onAddToPlan});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: SecondaryButton(
                text: 'Log as expense',
                icon: Icons.receipt_long_rounded,
                onPressed: onLogExpense,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: PrimaryButton(
                text: meal.isAvailable ? 'Add to plan' : 'Unavailable',
                icon: Icons.event_available_rounded,
                onPressed: meal.isAvailable ? onAddToPlan : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MealDetailBody extends ConsumerWidget {
  final Meal meal;

  const _MealDetailBody({required this.meal});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendor = ref.watch(vendorByIdProvider(meal.vendorId));
    final comparison = ref.watch(priceComparisonForItemProvider(meal.itemKey)).valueOrNull;
    final otherFromVendor = ref
        .watch(mealsForVendorProvider(meal.vendorId))
        .where((m) => m.id != meal.id && m.isAvailable)
        .take(4)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
      children: [
        _Hero(meal: meal).animate().fadeIn(duration: AppAnimations.normal),
        const SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                meal.name,
                style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (!meal.isAvailable)
              const StatusBadge(label: 'Unavailable', status: BadgeStatus.closed)
            else if (meal.hasOffer)
              StatusBadge(label: '${meal.discountPercent}% OFF', status: BadgeStatus.accepted),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            MealPriceLabel(
              meal: meal,
              style: context.textTheme.headlineSmall?.copyWith(
                color: context.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Icon(Icons.star_rounded, color: context.appColors.warning),
            const SizedBox(width: 4),
            Text(
              meal.ratingCount > 0 ? '${meal.rating.toStringAsFixed(1)} (${meal.ratingCount})' : 'No ratings yet',
              style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        if (meal.offerLabel != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            meal.offerLabel!,
            style: context.textTheme.bodySmall?.copyWith(color: context.appColors.warning, fontWeight: FontWeight.w600),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        MealTraitChips(meal: meal, includeMealTypes: true),
        const SizedBox(height: AppSpacing.xl),
        _VendorCard(meal: meal, vendor: vendor),
        const SizedBox(height: AppSpacing.xl),
        if (meal.description.trim().isNotEmpty) ...[
          const SectionHeader(title: 'About this meal'),
          const SizedBox(height: AppSpacing.sm),
          Text(meal.description, style: context.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xl),
        ],
        _ComparisonCard(meal: meal, comparison: comparison),
        if (meal.tags.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(title: 'Tags'),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final tag in meal.tags)
                Chip(
                  label: Text(tag),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: context.colorScheme.surfaceContainerHighest,
                ),
            ],
          ),
        ],
        if (otherFromVendor.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          SectionHeader(title: 'More from ${meal.vendorName}'),
          const SizedBox(height: AppSpacing.sm),
          for (final other in otherFromVendor)
            MealCard(
              meal: other,
              onTap: () => context.pushReplacementNamed(RouteNames.mealDetail, pathParameters: {'id': other.id}),
            ),
        ],
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  final Meal meal;

  const _Hero({required this.meal});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        gradient: context.appColors.cardGradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(
              meal.servesAt(MealType.beverage) ? Icons.local_cafe_rounded : Icons.restaurant_rounded,
              size: 72,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          Positioned(
            top: AppSpacing.md,
            left: AppSpacing.md,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: VegIndicator(isVeg: meal.isVeg, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _VendorCard extends StatelessWidget {
  final Meal meal;
  final Vendor? vendor;

  const _VendorCard({required this.meal, required this.vendor});

  @override
  Widget build(BuildContext context) {
    final v = vendor;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: context.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: context.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.storefront_rounded, color: context.colorScheme.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    v?.name ?? meal.vendorName,
                    style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    v?.locationLabel ?? meal.vendorLocation,
                    style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                  ),
                  if (v != null && v.openHours.isNotEmpty)
                    Text(
                      v.openHours,
                      style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                    ),
                ],
              ),
            ),
            if (v != null)
              StatusBadge(
                label: v.isOpen ? 'Open' : 'Closed',
                status: v.isOpen ? BadgeStatus.open : BadgeStatus.closed,
              ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonCard extends StatelessWidget {
  final Meal meal;
  final PriceComparison? comparison;

  const _ComparisonCard({required this.meal, required this.comparison});

  @override
  Widget build(BuildContext context) {
    final c = comparison;
    if (c == null) {
      return Card(
        margin: EdgeInsets.zero,
        color: context.colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(Icons.compare_arrows_rounded, color: context.colorScheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Only ${meal.vendorName} sells this dish right now, so there is nothing to compare.',
                  style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final cheapest = c.cheapest;
    final isCheapestHere = cheapest.id == meal.id;
    final saving = meal.effectivePrice - cheapest.effectivePrice;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: context.colorScheme.primary.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => showPriceComparisonSheet(context, itemKey: meal.itemKey),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(Icons.compare_arrows_rounded, color: context.colorScheme.primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sold at ${c.vendorCount} vendors',
                      style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isCheapestHere
                          ? 'This is the cheapest option on campus.'
                          : '${cheapest.vendorName} has it for ${cheapest.effectivePrice.asCurrency} '
                              '(save ${saving.asCurrency}).',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: isCheapestHere ? context.appColors.success : context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Compare',
                style: context.textTheme.labelLarge?.copyWith(color: context.colorScheme.primary),
              ),
              Icon(Icons.chevron_right_rounded, color: context.colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
