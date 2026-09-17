import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/entities/savings_goal.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Count of goals and overall progress, tapping through to the Savings screen.
class SavingsGoalsSummaryCard extends ConsumerWidget {
  const SavingsGoalsSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(savingsGoalsProvider).when(
          skipLoadingOnReload: true,
          skipLoadingOnRefresh: true,
          loading: () => ShimmerLoading.card(),
          error: (error, _) => ErrorState(
            error: error,
            compact: true,
            onRetry: () => ref.invalidate(savingsGoalsProvider),
          ),
          data: (goals) => _SummaryBody(goals: goals),
        );
  }
}

class _SummaryBody extends StatelessWidget {
  final List<SavingsGoal> goals;

  const _SummaryBody({required this.goals});

  @override
  Widget build(BuildContext context) {
    final saved = goals.fold(0.0, (sum, g) => sum + g.currentAmount);
    final target = goals.fold(0.0, (sum, g) => sum + g.targetAmount);
    final completed = goals.where((g) => g.isCompleted).length;
    final progress = target > 0 ? (saved / target).clamp(0.0, 1.0) : 0.0;
    final savingsColor = context.appColors.savings;

    return Card(
      child: InkWell(
        onTap: () => context.pushNamed(RouteNames.savings),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.savings_outlined, color: savingsColor),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Savings goals',
                      style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: context.colorScheme.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (goals.isEmpty)
                Text(
                  'No goals yet. Create one to start putting money aside for the things that matter.',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                )
              else ...[
                Text(
                  '${goals.length} ${goals.length == 1 ? 'goal' : 'goals'}'
                  '${completed > 0 ? ' • $completed completed' : ''}',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${saved.asCurrency} of ${target.asCurrency}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}%',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: savingsColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: context.colorScheme.surfaceContainerHighest,
                    color: savingsColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
