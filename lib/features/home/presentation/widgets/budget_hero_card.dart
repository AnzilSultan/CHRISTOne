import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/home/presentation/widgets/home_card.dart';
import 'package:christone/shared/widgets/cards/gradient_card.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Month-to-date budget hero. Shows a skeleton until the transaction stream
/// has delivered, a prompt when no monthly budget is set, and the live
/// budget / spent / remaining figures otherwise.
class BudgetHeroCard extends ConsumerWidget {
  const BudgetHeroCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(monthSummaryProvider);
    return summary.when(
      loading: () => ShimmerLoading.card(),
      error: (e, _) => HomeCard(
        child: ErrorState(
          error: e,
          compact: true,
          onRetry: () => ref.invalidate(transactionsProvider),
        ),
      ),
      data: (data) => data.hasBudget ? _BudgetHero(summary: data) : const _SetBudgetPrompt(),
    );
  }
}

class _SetBudgetPrompt extends StatelessWidget {
  const _SetBudgetPrompt();

  @override
  Widget build(BuildContext context) {
    return HomeCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, color: context.colorScheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Set your monthly budget',
                  style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Tell CHRISTOne how much you have to spend each month and this card will '
            'track what is left as you record expenses.',
            style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: () => context.pushNamed(RouteNames.settings),
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: const Text('Set budget'),
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetHero extends StatelessWidget {
  final MonthSummary summary;

  const _BudgetHero({required this.summary});

  @override
  Widget build(BuildContext context) {
    final budget = summary.monthlyBudget!;
    final remaining = summary.remainingBudget!;
    final usage = summary.budgetUsage!;
    final isOver = summary.isOverBudget;
    final percent = (usage * 100).clamp(0, 999).toStringAsFixed(0);
    final barColor = isOver ? context.appColors.warning : Colors.white;

    return GradientCard(
      onTap: () => context.go('/dashboard'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Monthly budget',
                  style: context.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                summary.range.start.monthYear,
                style: context.textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            (isOver ? -remaining : remaining).asCurrency,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            isOver ? 'over budget this month' : 'remaining this month',
            style: context.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            label: '$percent% of monthly budget used',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: LinearProgressIndicator(
                value: usage.clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                color: barColor,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _HeroFigure(label: 'Spent', value: summary.expense.asCurrency),
              ),
              Expanded(
                child: _HeroFigure(label: 'Budget', value: budget.asCurrency),
              ),
              Expanded(
                child: _HeroFigure(label: 'Used', value: '$percent%', alignEnd: true),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroFigure extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;

  const _HeroFigure({required this.label, required this.value, this.alignEnd = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(color: Colors.white.withValues(alpha: 0.8)),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
