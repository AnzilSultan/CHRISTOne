import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/meals/domain/entities/meal_combo.dart';
import 'package:christone/features/meals/presentation/widgets/diet_indicator.dart';
import 'package:flutter/material.dart';

/// Compact horizontal-list card for a combo deal.
class ComboCard extends StatelessWidget {
  final MealCombo combo;
  final VoidCallback? onTap;

  const ComboCard({super.key, required this.combo, this.onTap});

  @override
  Widget build(BuildContext context) {
    final muted = !combo.isAvailable;
    return Opacity(
      opacity: muted ? 0.6 : 1,
      child: SizedBox(
        width: 240,
        child: Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: BorderSide(color: context.colorScheme.outlineVariant),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      VegIndicator(isVeg: combo.isVeg),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          combo.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (combo.isCrossVendor)
                        Tooltip(
                          message: 'Items from two vendors',
                          child: Icon(Icons.alt_route_rounded, size: 16, color: context.appColors.info),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    combo.itemsLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    combo.vendorLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Text(
                        combo.comboPrice.asCurrency,
                        style: context.textTheme.titleMedium?.copyWith(
                          color: context.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (combo.savings > 0)
                        Flexible(
                          child: Text(
                            'save ${combo.savings.asCurrency}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelSmall?.copyWith(
                              color: context.appColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      const Spacer(),
                      if (muted)
                        Text(
                          'Unavailable',
                          style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.error),
                        )
                      else if (combo.mealType != null)
                        Text(
                          combo.mealType!.label,
                          style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet listing everything inside a combo, with links to each meal.
Future<void> showComboDetailsSheet(
  BuildContext context,
  MealCombo combo, {
  required void Function(String mealId) onOpenMeal,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.colorScheme.surface,
    builder: (sheetContext) {
      final hasIds = combo.mealIds.length == combo.mealNames.length;
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                VegIndicator(isVeg: combo.isVeg),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    combo.name,
                    style: sheetContext.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(combo.description, style: sheetContext.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              combo.vendorLabel,
              style: sheetContext.textTheme.bodySmall?.copyWith(color: sheetContext.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: combo.mealNames.length,
                itemBuilder: (_, index) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restaurant_rounded),
                  title: Text(combo.mealNames[index]),
                  trailing: hasIds ? const Icon(Icons.chevron_right_rounded) : null,
                  onTap: hasIds
                      ? () {
                          Navigator.of(sheetContext).pop();
                          onOpenMeal(combo.mealIds[index]);
                        }
                      : null,
                ),
              ),
            ),
            const Divider(),
            Row(
              children: [
                Text('Combo price', style: sheetContext.textTheme.bodyMedium),
                const Spacer(),
                if (combo.savings > 0) ...[
                  Text(
                    combo.originalPrice.asCurrency,
                    style: sheetContext.textTheme.bodySmall?.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: sheetContext.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Text(
                  combo.comboPrice.asCurrency,
                  style: sheetContext.textTheme.titleLarge?.copyWith(
                    color: sheetContext.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (combo.savings > 0)
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'You save ${combo.savings.asCurrency} (${combo.discountPercent}%)',
                  style: sheetContext.textTheme.labelMedium?.copyWith(color: sheetContext.appColors.success),
                ),
              ),
          ],
        ),
      );
    },
  );
}
