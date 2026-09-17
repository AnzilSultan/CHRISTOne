import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:flutter/material.dart';

/// The familiar Indian veg (green) / non-veg (red) square marker.
class VegIndicator extends StatelessWidget {
  final bool isVeg;
  final double size;

  const VegIndicator({super.key, required this.isVeg, this.size = 14});

  @override
  Widget build(BuildContext context) {
    final color = isVeg ? context.appColors.success : context.appColors.expense;
    return Semantics(
      label: isVeg ? 'Vegetarian' : 'Non-vegetarian',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(size * 0.2),
        ),
        child: Center(
          child: Container(
            width: size * 0.5,
            height: size * 0.5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

/// Small pill used for dietary / quality tags on cards and the detail screen.
class TraitChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const TraitChip({super.key, required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.isDarkMode ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Every dietary/quality trait of a meal as a wrapped row of chips.
class MealTraitChips extends StatelessWidget {
  final Meal meal;
  final bool includeMealTypes;

  const MealTraitChips({super.key, required this.meal, this.includeMealTypes = false});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        TraitChip(
          label: meal.isVeg ? 'Veg' : 'Non-Veg',
          icon: meal.isVeg ? Icons.eco_rounded : Icons.set_meal_rounded,
          color: meal.isVeg ? colors.success : colors.expense,
        ),
        if (meal.isJainFriendly)
          TraitChip(label: 'Jain-friendly', icon: Icons.spa_rounded, color: colors.savings),
        if (meal.isHealthy)
          TraitChip(label: 'Healthy', icon: Icons.favorite_rounded, color: colors.info),
        if (meal.isBudgetFriendly)
          TraitChip(label: 'Budget-friendly', icon: Icons.savings_rounded, color: colors.income),
        if (meal.hasOffer)
          TraitChip(
            label: meal.offerLabel ?? '${meal.discountPercent}% off',
            icon: Icons.local_offer_rounded,
            color: colors.warning,
          ),
        if (includeMealTypes)
          for (final type in meal.mealTypes)
            TraitChip(label: type.label, icon: Icons.schedule_rounded, color: context.colorScheme.primary),
      ],
    );
  }
}

/// Current price with the struck-through list price when discounted.
class MealPriceLabel extends StatelessWidget {
  final Meal meal;
  final TextStyle? style;

  const MealPriceLabel({super.key, required this.meal, this.style});

  @override
  Widget build(BuildContext context) {
    final priceStyle = style ??
        context.textTheme.titleMedium?.copyWith(
          color: context.colorScheme.primary,
          fontWeight: FontWeight.bold,
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (meal.hasOffer) ...[
          Text(
            meal.price.asCurrency,
            style: context.textTheme.bodySmall?.copyWith(
              decoration: TextDecoration.lineThrough,
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Text(meal.effectivePrice.asCurrency, style: priceStyle),
      ],
    );
  }
}
