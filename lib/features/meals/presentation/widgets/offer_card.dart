import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/features/meals/domain/entities/offer.dart';
import 'package:flutter/material.dart';

class OfferCard extends StatelessWidget {
  final Offer offer;
  final VoidCallback? onTap;

  const OfferCard({super.key, required this.offer, this.onTap});

  @override
  Widget build(BuildContext context) {
    final daysLeft = offer.daysLeft(DateTime.now());
    final endsSoon = daysLeft <= 3;
    final scope = offer.appliesToMeal
        ? 'On a meal'
        : offer.appliesToCombo
            ? 'On a combo'
            : 'Whole menu';

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: context.appColors.warning.withValues(alpha: 0.4)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: context.appColors.warning.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                alignment: Alignment.center,
                child: offer.hasDiscountPercent
                    ? Text(
                        '${offer.discountPercent!.round()}%',
                        style: context.textTheme.titleMedium?.copyWith(
                          color: context.appColors.warning,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    : Icon(Icons.local_offer_rounded, color: context.appColors.warning),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      offer.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _Meta(icon: Icons.storefront_rounded, text: offer.vendorName),
                        _Meta(icon: Icons.sell_outlined, text: scope),
                        _Meta(
                          icon: Icons.event_rounded,
                          text: daysLeft == 0
                              ? 'Ends today'
                              : 'Till ${offer.validUntil.formattedShort} ($daysLeft d)',
                          color: endsSoon ? context.colorScheme.error : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onTap != null) Icon(Icons.chevron_right_rounded, color: context.colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const _Meta({required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: c),
        const SizedBox(width: 3),
        Text(text, style: context.textTheme.labelSmall?.copyWith(color: c)),
      ],
    );
  }
}
