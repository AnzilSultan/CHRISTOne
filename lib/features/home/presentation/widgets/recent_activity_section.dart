import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/home/presentation/widgets/home_card.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:christone/shared/widgets/modals/transaction_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The last few transactions; tapping one opens the shared modal in edit mode.
class RecentActivitySection extends ConsumerWidget {
  const RecentActivitySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentTransactionsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Recent activity',
          actionLabel: 'See all',
          onAction: () => context.go('/dashboard/transactions'),
        ),
        const SizedBox(height: AppSpacing.sm),
        recent.when(
          loading: () => ShimmerLoading.list(count: 2),
          error: (e, _) => HomeCard(
            child: ErrorState(
              error: e,
              compact: true,
              onRetry: () => ref.invalidate(transactionsProvider),
            ),
          ),
          data: (transactions) {
            if (transactions.isEmpty) {
              return HomeCard(
                child: EmptyState(
                  icon: Icons.receipt_long_outlined,
                  message: 'No transactions yet. Record your first expense or income and it '
                      'will show up here.',
                  actionLabel: 'Add transaction',
                  onAction: () => showTransactionModal(context),
                ),
              );
            }
            return HomeCard(
              child: Column(
                children: [
                  for (var i = 0; i < transactions.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _TransactionRow(transaction: transactions[i]),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _TransactionRow extends StatelessWidget {
  final Transaction transaction;

  const _TransactionRow({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final color = transaction.isIncome ? context.appColors.income : context.appColors.expense;
    final sign = transaction.isIncome ? '+' : '−';

    return InkWell(
      onTap: () => showTransactionModal(context, existing: transaction),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: context.isDarkMode ? 0.22 : 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(transaction.category.icon, color: color, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${transaction.category.displayName} · ${transaction.date.relativeDate}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '$sign${transaction.amount.asCurrency}',
              style: context.textTheme.titleSmall?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
