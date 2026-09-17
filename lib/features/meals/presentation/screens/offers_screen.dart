import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/meals/domain/entities/meal_combo.dart';
import 'package:christone/features/meals/domain/entities/offer.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/features/meals/presentation/widgets/combo_card.dart';
import 'package:christone/features/meals/presentation/widgets/meal_card.dart';
import 'package:christone/features/meals/presentation/widgets/offer_card.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OffersScreen extends ConsumerWidget {
  const OffersScreen({super.key});

  void _openOffer(BuildContext context, WidgetRef ref, Offer offer, List<MealCombo> combos) {
    if (offer.appliesToMeal) {
      context.pushNamed(RouteNames.mealDetail, pathParameters: {'id': offer.mealId!});
      return;
    }
    if (offer.appliesToCombo) {
      final combo = combos.firstWhereOrNull((c) => c.id == offer.comboId);
      if (combo != null) {
        showComboDetailsSheet(
          context,
          combo,
          onOpenMeal: (id) => context.pushNamed(RouteNames.mealDetail, pathParameters: {'id': id}),
        );
        return;
      }
    }
    // Vendor-wide offer: show that vendor's menu.
    clearMealFilters(ref);
    ref.read(vendorFilterProvider.notifier).state = offer.vendorId;
    context.goNamed(RouteNames.meals);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offersAsync = ref.watch(offersProvider);
    final discountedAsync = ref.watch(discountedMealsProvider);
    final combos = ref.watch(combosProvider).valueOrNull ?? const <MealCombo>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Offers & Deals')),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(offersProvider);
            ref.invalidate(mealsProvider);
          },
          child: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
              const SliverToBoxAdapter(
                child: SectionHeader(title: 'Active offers', padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg)),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
              offersAsync.when(
                loading: () => SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  sliver: SliverToBoxAdapter(child: ShimmerLoading.list(count: 2)),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: ErrorState(error: e, compact: true, onRetry: () => ref.invalidate(offersProvider)),
                ),
                data: (offers) {
                  if (offers.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: EmptyState(
                        icon: Icons.local_offer_outlined,
                        title: 'No offers right now',
                        message: 'Vendors have not published any promotions for today. Check back soon.',
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    sliver: SliverList.builder(
                      itemCount: offers.length,
                      itemBuilder: (_, index) {
                        final offer = offers[index];
                        return OfferCard(
                          offer: offer,
                          onTap: () => _openOffer(context, ref, offer, combos),
                        )
                            .animate()
                            .fadeIn(delay: Duration(milliseconds: 40 * index), duration: AppAnimations.normal)
                            .slideY(begin: 0.05, curve: AppAnimations.entranceCurve);
                      },
                    ),
                  );
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
              const SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Discounted meals',
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
              discountedAsync.when(
                loading: () => SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  sliver: SliverToBoxAdapter(child: ShimmerLoading.list(count: 3)),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: ErrorState(error: e, compact: true, onRetry: () => ref.invalidate(mealsProvider)),
                ),
                data: (meals) {
                  if (meals.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                          'No meals are discounted at the moment.',
                          style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceVariant),
                        ),
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxxl),
                    sliver: SliverList.builder(
                      itemCount: meals.length,
                      itemBuilder: (_, index) => MealCard(meal: meals[index]),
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
