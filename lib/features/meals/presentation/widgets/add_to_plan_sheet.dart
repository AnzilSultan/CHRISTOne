import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/meals/domain/entities/meal.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Picks week, day and slot for [meal] and persists it into that week's plan.
/// Resolves to true only after Firestore confirmed the write.
Future<bool> showAddToPlanSheet(BuildContext context, Meal meal) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) => _AddToPlanSheet(meal: meal),
  );
  return saved ?? false;
}

class _AddToPlanSheet extends ConsumerStatefulWidget {
  final Meal meal;

  const _AddToPlanSheet({required this.meal});

  @override
  ConsumerState<_AddToPlanSheet> createState() => _AddToPlanSheetState();
}

class _AddToPlanSheetState extends ConsumerState<_AddToPlanSheet> {
  late final DateTime _thisWeek = MealPlan.weekStartFor(DateTime.now());
  late DateTime _week = _thisWeek;
  late PlanDay _day = PlanDay.forDate(DateTime.now());
  late MealSlotType _slot = _defaultSlot();
  bool _saving = false;

  MealSlotType _defaultSlot() {
    final types = widget.meal.mealTypes;
    for (final slot in MealSlotType.values) {
      if (types.contains(slot.mealType)) return slot;
    }
    return MealSlotType.lunch;
  }

  DateTime get _nextWeek => _thisWeek.add(const Duration(days: 7));

  Future<void> _save() async {
    setState(() => _saving = true);
    final failure = await saveSlotToPlan(
      ref,
      weekDate: _week,
      day: _day,
      slot: _slot,
      meal: widget.meal,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (failure != null) {
      AppSnackbar.showError(context, failure.message);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final meal = widget.meal;
    final weekKey = MealPlan.weekKeyFor(_week);
    final planAsync = ref.watch(mealPlanForWeekProvider(weekKey));
    final existing = planAsync.valueOrNull?.slotFor(_day, _slot);
    final replacing = existing != null && existing.mealId != meal.id;

    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg + context.bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add to meal plan', style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${meal.name} • ${meal.vendorName} • ${meal.effectivePrice.asCurrency}',
              style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Week', style: context.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<DateTime>(
              segments: [
                ButtonSegment(value: _thisWeek, label: Text('This week (${_thisWeek.formattedShort})')),
                ButtonSegment(value: _nextWeek, label: Text('Next week (${_nextWeek.formattedShort})')),
              ],
              selected: {_week},
              onSelectionChanged: (s) => setState(() => _week = s.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Day', style: context.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final day in PlanDay.values)
                  ChoiceChip(
                    label: Text(day.shortLabel),
                    selected: _day == day,
                    onSelected: (_) => setState(() => _day = day),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Slot', style: context.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<MealSlotType>(
              segments: [
                for (final slot in MealSlotType.values)
                  ButtonSegment(value: slot, label: Text(slot.label)),
              ],
              selected: {_slot},
              onSelectionChanged: (s) => setState(() => _slot = s.first),
            ),
            const SizedBox(height: AppSpacing.md),
            if (replacing)
              Row(
                children: [
                  Icon(Icons.swap_horiz_rounded, size: 18, color: context.appColors.warning),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Replaces ${existing.name} (${existing.price.asCurrency}) in this slot.',
                      style: context.textTheme.bodySmall?.copyWith(color: context.appColors.warning),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              text: 'Add to ${_day.label} ${_slot.label.toLowerCase()}',
              icon: Icons.event_available_rounded,
              isLoading: _saving || (planAsync.isLoading && !planAsync.hasValue),
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
