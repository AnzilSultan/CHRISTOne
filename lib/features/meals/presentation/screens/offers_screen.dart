import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';

class OffersScreen extends ConsumerWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offersAsync = ref.watch(offersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deals & Offers'),
      ),
      body: offersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (offers) {
          if (offers.isEmpty) {
            return const EmptyState(
              icon: Icons.local_offer_outlined,
              title: 'No Active Offers',
              message: 'Check back later for exciting deals on campus food!',
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final offer = offers[index];
              final price = offer.price;
              final discountedPrice = offer.discountedPrice ?? price;
              final savings = price - discountedPrice;
              final percentOff = price > 0 ? ((savings / price) * 100).toInt() : 0;

              return Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    context.pushNamed(RouteNames.mealDetail, pathParameters: {'id': offer.id});
                  },
                  child: Row(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        color: context.colorScheme.primary.withValues(alpha: 0.1),
                        child: offer.imageUrl != null 
                            ? Image.network(offer.imageUrl!, fit: BoxFit.cover)
                            : Icon(Icons.local_offer, color: context.colorScheme.primary),
                      ),
                      Expanded(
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
                                      offer.name,
                                      style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (percentOff > 0)
                                    StatusBadge(
                                      label: '$percentOff% OFF',
                                      status: BadgeStatus.rejected,
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                offer.vendorName,
                                style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  if (discountedPrice < price) ...[
                                    Text(
                                      '${AppConstants.currencySymbol}${price.toStringAsFixed(0)}',
                                      style: context.textTheme.bodyMedium?.copyWith(
                                        decoration: TextDecoration.lineThrough,
                                        color: context.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                  ],
                                  Text(
                                    '${AppConstants.currencySymbol}${discountedPrice.toStringAsFixed(0)}',
                                    style: context.textTheme.titleMedium?.copyWith(
                                      color: context.colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (savings > 0)
                                    Text(
                                      'Save ${AppConstants.currencySymbol}${savings.toStringAsFixed(0)}',
                                      style: context.textTheme.bodySmall?.copyWith(
                                        color: context.appColors.success,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
