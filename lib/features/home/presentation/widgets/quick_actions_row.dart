import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/shared/widgets/modals/transaction_modal.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Horizontal strip of the five most common actions, all wired.
class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = <_QuickAction>[
      _QuickAction(
        icon: Icons.remove_circle_outline_rounded,
        label: 'Add Expense',
        color: context.appColors.expense,
        onTap: () => showTransactionModal(context),
      ),
      _QuickAction(
        icon: Icons.add_circle_outline_rounded,
        label: 'Add Income',
        color: context.appColors.income,
        onTap: () => showTransactionModal(context, initialType: TransactionType.income),
      ),
      _QuickAction(
        icon: Icons.restaurant_menu_rounded,
        label: 'Meal Plan',
        color: context.colorScheme.primary,
        onTap: () => context.goNamed(RouteNames.mealPlanner),
      ),
      _QuickAction(
        icon: Icons.local_offer_outlined,
        label: 'Offers',
        color: context.appColors.warning,
        onTap: () => context.goNamed(RouteNames.offers),
      ),
      _QuickAction(
        icon: Icons.work_outline_rounded,
        label: 'Projects',
        color: context.appColors.info,
        onTap: () => context.go('/campus'),
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            actions[i],
          ],
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SizedBox(
          width: 76,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: context.isDarkMode ? 0.22 : 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
