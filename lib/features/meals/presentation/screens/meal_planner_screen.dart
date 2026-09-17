import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:christone/features/meals/domain/services/meal_recommendation_service.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/features/meals/presentation/widgets/meal_picker_sheet.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/cards/gradient_card.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/modals/transaction_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MealPlannerScreen extends ConsumerStatefulWidget {
  const MealPlannerScreen({super.key});

  @override
  ConsumerState<MealPlannerScreen> createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends ConsumerState<MealPlannerScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final DateTime _thisWeek = MealPlan.weekStartFor(DateTime.now());
  late DateTime _week = _thisWeek;

  /// Local edits per week key; a key is "dirty" until it is saved.
  final Map<String, MealPlan> _drafts = {};
  final Set<String> _dirty = {};
  bool _saving = false;

  DateTime get _nextWeek => _thisWeek.add(const Duration(days: 7));
  String get _weekKey => MealPlan.weekKeyFor(_week);
  bool get _isCurrentWeek => _week == _thisWeek;
  bool get _hasUnsavedChanges => _dirty.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: PlanDay.values.length,
      vsync: this,
      initialIndex: PlanDay.forDate(DateTime.now()).index,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  MealPlan? _resolveDraft(AsyncValue<MealPlan?> planAsync, String uid) {
    final key = _weekKey;
    if (_dirty.contains(key)) return _drafts[key];
    if (!planAsync.hasValue) return _drafts[key];
    final plan = planAsync.value ?? MealPlan.empty(userId: uid, date: _week);
    _drafts[key] = plan;
    return plan;
  }

  void _updateDraft(MealPlan updated) {
    setState(() {
      _drafts[_weekKey] = updated;
      _dirty.add(_weekKey);
    });
  }

  Future<void> _pickMeal(MealPlan draft, PlanDay day, MealSlotType slot, double? perMealBudget) async {
    final meal = await showMealPickerSheet(context, slot: slot, perMealBudget: perMealBudget);
    if (!mounted || meal == null) return;
    _updateDraft(draft.withSlot(day, slot, PlannedMeal.fromMeal(meal)));
  }

  Future<void> _logExpense(PlannedMeal planned) async {
    final saved = await showTransactionModal(
      context,
      initialType: TransactionType.expense,
      initialCategory: TransactionCategory.food,
      initialAmount: planned.price,
      initialTitle: '${planned.name} at ${planned.vendorName}',
    );
    if (!mounted || !saved) return;
    AppSnackbar.showSuccess(context, '${planned.price.asCurrency} logged under Food.');
  }

  Future<void> _save(MealPlan draft, double? weeklyBudget) async {
    setState(() => _saving = true);
    final key = draft.weekKey;
    final result = await ref.read(mealsRepositoryProvider).saveMealPlan(
          draft.copyWith(weeklyBudget: weeklyBudget),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    result.fold(
      (failure) => AppSnackbar.showError(context, failure.message),
      (_) {
        setState(() => _dirty.remove(key));
        AppSnackbar.showSuccess(
          context,
          'Plan saved • ${draft.slotsFilled} meals, ${draft.plannedCost.asCurrency} planned.',
        );
      },
    );
  }

  Future<bool> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your meal plan has unsaved changes.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Keep editing')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Discard')),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _switchWeek(DateTime week) async {
    if (week == _week) return;
    setState(() {
      _week = week;
      _tabController.index = week == _thisWeek ? PlanDay.forDate(DateTime.now()).index : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final uid = user?.uid ?? '';
    final weeklyBudget = (user?.weeklyMealBudget ?? 0) > 0 ? user!.weeklyMealBudget : null;
    final perMealBudget = MealRecommendationService.perMealBudget(weeklyBudget);
    final planAsync = ref.watch(mealPlanForWeekProvider(_weekKey));
    final actualAsync = ref.watch(plannedVsActualProvider);
    final draft = _resolveDraft(planAsync, uid);

    return PopScope(
      canPop: !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && mounted) {
          setState(_dirty.clear);
          if (context.mounted) context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Meal Planner'),
          actions: [
            IconButton(
              tooltip: 'Browse meals',
              icon: const Icon(Icons.restaurant_menu_rounded),
              onPressed: () => context.goNamed(RouteNames.meals),
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final day in PlanDay.values)
                Tab(text: '${day.shortLabel} ${day.dateIn(_week).day}'),
            ],
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                child: SegmentedButton<DateTime>(
                  segments: [
                    ButtonSegment(value: _thisWeek, label: Text('This week • ${_thisWeek.formattedShort}')),
                    ButtonSegment(value: _nextWeek, label: Text('Next week • ${_nextWeek.formattedShort}')),
                  ],
                  selected: {_week},
                  onSelectionChanged: (s) => _switchWeek(s.first),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _SummaryCard(
                  weeklyBudget: weeklyBudget,
                  plannedCost: draft?.plannedCost ?? 0,
                  slotsFilled: draft?.slotsFilled ?? 0,
                  actualFoodSpend: _isCurrentWeek ? actualAsync.valueOrNull?.actualFoodSpend : null,
                  isCurrentWeek: _isCurrentWeek,
                ),
              ),
              Expanded(
                child: planAsync.when(
                  loading: () => draft == null
                      ? Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: ShimmerLoading.list())
                      : _DayPages(
                          controller: _tabController,
                          draft: draft,
                          week: _week,
                          perMealBudget: perMealBudget,
                          onPick: (day, slot) => _pickMeal(draft, day, slot, perMealBudget),
                          onRemove: (day, slot) => _updateDraft(draft.withSlot(day, slot, null)),
                          onLogExpense: _logExpense,
                        ),
                  error: (e, _) => ErrorState(
                    error: e,
                    onRetry: () => ref.invalidate(mealPlanForWeekProvider(_weekKey)),
                  ),
                  data: (_) => draft == null
                      ? const SizedBox.shrink()
                      : _DayPages(
                          controller: _tabController,
                          draft: draft,
                          week: _week,
                          perMealBudget: perMealBudget,
                          onPick: (day, slot) => _pickMeal(draft, day, slot, perMealBudget),
                          onRemove: (day, slot) => _updateDraft(draft.withSlot(day, slot, null)),
                          onLogExpense: _logExpense,
                        ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
            child: PrimaryButton(
              text: _dirty.contains(_weekKey) ? 'Save plan' : 'Plan saved',
              icon: _dirty.contains(_weekKey) ? Icons.save_rounded : Icons.check_rounded,
              isLoading: _saving,
              onPressed: draft != null && _dirty.contains(_weekKey) && uid.isNotEmpty
                  ? () => _save(draft, weeklyBudget)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final double? weeklyBudget;
  final double plannedCost;
  final int slotsFilled;
  final double? actualFoodSpend;
  final bool isCurrentWeek;

  const _SummaryCard({
    required this.weeklyBudget,
    required this.plannedCost,
    required this.slotsFilled,
    required this.actualFoodSpend,
    required this.isCurrentWeek,
  });

  @override
  Widget build(BuildContext context) {
    final budget = weeklyBudget;
    final remaining = budget == null ? null : budget - plannedCost;
    final progress = budget == null || budget <= 0 ? 0.0 : (plannedCost / budget).clamp(0.0, 1.0);
    final over = remaining != null && remaining < 0;
    final barColor = over ? context.appColors.expense : context.appColors.success;

    return GradientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_rounded, size: 22),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  isCurrentWeek ? 'This week at a glance' : 'Next week at a glance',
                  style: context.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '$slotsFilled/${MealPlan.slotsPerWeek} slots',
                style: context.textTheme.labelMedium?.copyWith(color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (budget == null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No weekly meal budget set',
                  style: context.textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Planned so far: ${plannedCost.asCurrency}. Set a weekly meal budget in your profile to '
                  'see how much is left and get a per-meal budget (weekly ÷ ${AppConstants.mealsPerWeek}).',
                  style: context.textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: context.colorScheme.primary,
                    ),
                    onPressed: () => context.pushNamed(RouteNames.editProfile),
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Set budget'),
                  ),
                ),
              ],
            )
          else ...[
            Row(
              children: [
                Expanded(child: _Stat(label: 'Weekly budget', value: budget.asCurrency)),
                Expanded(child: _Stat(label: 'Planned', value: plannedCost.asCurrency)),
                Expanded(
                  child: _Stat(
                    label: isCurrentWeek ? 'Actual spend' : 'Actual spend',
                    value: isCurrentWeek ? (actualFoodSpend?.asCurrency ?? '…') : '—',
                    hint: isCurrentWeek ? 'Food expenses' : 'Starts next week',
                  ),
                ),
                Expanded(
                  child: _Stat(
                    label: over ? 'Over by' : 'Remaining',
                    value: remaining!.abs().asCurrency,
                    valueColor: over ? context.appColors.expense : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xs),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: Colors.white24,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Per-meal budget ${(budget / AppConstants.mealsPerWeek).asCurrency} '
              '(${budget.asCurrency} ÷ ${AppConstants.mealsPerWeek} meals)',
              style: context.textTheme.labelSmall?.copyWith(color: Colors.white70),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final String? hint;
  final Color? valueColor;

  const _Stat({required this.label, required this.value, this.hint, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.labelSmall?.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: context.textTheme.titleMedium?.copyWith(
              color: valueColor ?? Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (hint != null)
          Text(
            hint!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.labelSmall?.copyWith(color: Colors.white60, fontSize: 10),
          ),
      ],
    );
  }
}

class _DayPages extends StatelessWidget {
  final TabController controller;
  final MealPlan draft;
  final DateTime week;
  final double? perMealBudget;
  final void Function(PlanDay day, MealSlotType slot) onPick;
  final void Function(PlanDay day, MealSlotType slot) onRemove;
  final void Function(PlannedMeal planned) onLogExpense;

  const _DayPages({
    required this.controller,
    required this.draft,
    required this.week,
    required this.perMealBudget,
    required this.onPick,
    required this.onRemove,
    required this.onLogExpense,
  });

  @override
  Widget build(BuildContext context) {
    return TabBarView(
      controller: controller,
      children: [
        for (final day in PlanDay.values)
          ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    Text(
                      '${day.label}, ${day.dateIn(week).formattedShort}',
                      style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Text(
                      'Day total ${draft.daySlot(day).plannedCost.asCurrency}',
                      style: context.textTheme.labelMedium?.copyWith(color: context.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              for (final slot in MealSlotType.values)
                _SlotCard(
                  slot: slot,
                  planned: draft.slotFor(day, slot),
                  perMealBudget: perMealBudget,
                  onPick: () => onPick(day, slot),
                  onRemove: () => onRemove(day, slot),
                  onLogExpense: onLogExpense,
                ),
            ],
          ),
      ],
    );
  }
}

class _SlotCard extends StatelessWidget {
  final MealSlotType slot;
  final PlannedMeal? planned;
  final double? perMealBudget;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final void Function(PlannedMeal planned) onLogExpense;

  const _SlotCard({
    required this.slot,
    required this.planned,
    required this.perMealBudget,
    required this.onPick,
    required this.onRemove,
    required this.onLogExpense,
  });

  IconData get _icon {
    switch (slot) {
      case MealSlotType.breakfast:
        return Icons.free_breakfast_rounded;
      case MealSlotType.lunch:
        return Icons.lunch_dining_rounded;
      case MealSlotType.dinner:
        return Icons.dinner_dining_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = planned;
    final overBudget = p != null && perMealBudget != null && p.price > perMealBudget!;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(
          color: p == null ? context.colorScheme.outlineVariant : context.colorScheme.primary.withValues(alpha: 0.35),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_icon, size: 20, color: context.colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(slot.label, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        slot.timeHint,
                        style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (p == null)
                  FilledButton.tonalIcon(
                    onPressed: onPick,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add'),
                  )
                else
                  PopupMenuButton<String>(
                    tooltip: 'Slot actions',
                    onSelected: (value) {
                      switch (value) {
                        case 'change':
                          onPick();
                        case 'log':
                          onLogExpense(p);
                        case 'remove':
                          onRemove();
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'change', child: ListTile(leading: Icon(Icons.swap_horiz_rounded), title: Text('Change meal'))),
                      PopupMenuItem(value: 'log', child: ListTile(leading: Icon(Icons.receipt_long_rounded), title: Text('Log as expense'))),
                      PopupMenuItem(value: 'remove', child: ListTile(leading: Icon(Icons.delete_outline_rounded), title: Text('Remove'))),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (p == null)
              Text(
                'Nothing planned yet',
                style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
              )
            else
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: context.colorScheme.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            p.vendorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          p.price.asCurrency,
                          style: context.textTheme.titleSmall?.copyWith(
                            color: context.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (overBudget)
                          Text(
                            'over per-meal budget',
                            style: context.textTheme.labelSmall?.copyWith(color: context.appColors.warning),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
