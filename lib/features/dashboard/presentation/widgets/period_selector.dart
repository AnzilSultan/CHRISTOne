import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Horizontal chips bound to [dashboardPeriodProvider], shared by the
/// Dashboard and Analytics screens so both always show the same period.
class PeriodSelector extends ConsumerWidget {
  const PeriodSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(dashboardPeriodProvider);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final period in DashboardPeriod.values)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: ChoiceChip(
                label: Text(period.label),
                selected: period == selected,
                onSelected: (_) => ref.read(dashboardPeriodProvider.notifier).state = period,
              ),
            ),
        ],
      ),
    );
  }
}
