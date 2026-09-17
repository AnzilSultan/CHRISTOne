import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/services/meal_catalogue_service.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/features/meals/presentation/widgets/diet_indicator.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Real cross-vendor price comparison from the catalogue. With [itemKey] the
/// sheet shows that one dish; without it, every dish sold by 2+ vendors.
Future<void> showPriceComparisonSheet(BuildContext context, {String? itemKey}) {
  return showModalBottomSheet<void>(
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
      initialChildSize: itemKey == null ? 0.75 : 0.55,
      minChildSize: 0.35,
      maxChildSize: 0.95,
      builder: (_, controller) => PriceComparisonSheet(itemKey: itemKey, scrollController: controller),
    ),
  );
}

class PriceComparisonSheet extends ConsumerWidget {
  final String? itemKey;
  final ScrollController scrollController;

  const PriceComparisonSheet({super.key, this.itemKey, required this.scrollController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comparisonsAsync = ref.watch(priceComparisonProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
          child: Text(
            'Compare prices',
            style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            'Same dish, different counters. Prices are what each vendor charges right now.',
            style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: comparisonsAsync.when(
            loading: () => Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ShimmerLoading.list(),
            ),
            error: (e, _) => ErrorState(error: e, onRetry: () => ref.invalidate(mealsProvider)),
            data: (all) {
              final items = itemKey == null ? all : all.where((c) => c.itemKey == itemKey).toList();
              if (items.isEmpty) {
                return EmptyState(
                  icon: Icons.compare_arrows_rounded,
                  title: 'Nothing to compare',
                  message: itemKey == null
                      ? 'No dish is currently sold by more than one vendor.'
                      : 'Only one vendor sells this dish at the moment.',
                );
              }
              return ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, index) => _ComparisonTile(comparison: items[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ComparisonTile extends StatelessWidget {
  final PriceComparison comparison;

  const _ComparisonTile({required this.comparison});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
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
              children: [
                VegIndicator(isVeg: comparison.cheapest.isVeg),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    comparison.displayName,
                    style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (comparison.maxSaving > 0)
                  Text(
                    'save up to ${comparison.maxSaving.asCurrency}',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.appColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < comparison.options.length; i++)
              _OptionRow(meal: comparison.options[i], isCheapest: i == 0),
          ],
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  final Meal meal;
  final bool isCheapest;

  const _OptionRow({required this.meal, required this.isCheapest});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      onTap: () {
        Navigator.of(context).pop();
        context.pushNamed(RouteNames.mealDetail, pathParameters: {'id': meal.id});
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              isCheapest ? Icons.emoji_events_rounded : Icons.storefront_outlined,
              size: 18,
              color: isCheapest ? context.appColors.success : context.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.vendorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: isCheapest ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  Text(
                    meal.vendorLocation,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            MealPriceLabel(
              meal: meal,
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: isCheapest ? context.appColors.success : context.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
