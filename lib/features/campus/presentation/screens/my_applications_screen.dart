import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/campus/presentation/widgets/campus_status.dart';
import 'package:christone/features/campus/presentation/widgets/confirm_dialog.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/buttons/secondary_button.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MyApplicationsScreen extends ConsumerWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applications = ref.watch(myApplicationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My applications')),
      body: SafeArea(
        child: applications.when(
          loading:
              () => Padding(
                padding: AppSpacing.paddingAllLg,
                child: ShimmerLoading.list(),
              ),
          error:
              (error, _) => ErrorState(
                error: error,
                onRetry: () => ref.invalidate(myApplicationsProvider),
              ),
          data: (items) {
            if (items.isEmpty) {
              return EmptyState(
                icon: Icons.assignment_outlined,
                title: 'No applications yet',
                message:
                    'Projects you apply to will show up here with their status.',
                actionLabel: 'Browse projects',
                onAction: () => context.goNamed(RouteNames.campus),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              itemCount: items.length,
              separatorBuilder:
                  (_, __) => const SizedBox(height: AppSpacing.md),
              itemBuilder:
                  (context, index) =>
                      _ApplicationCard(application: items[index]),
            );
          },
        ),
      ),
    );
  }
}

class _ApplicationCard extends ConsumerStatefulWidget {
  final Application application;

  const _ApplicationCard({required this.application});

  @override
  ConsumerState<_ApplicationCard> createState() => _ApplicationCardState();
}

class _ApplicationCardState extends ConsumerState<_ApplicationCard> {
  bool _busy = false;

  Application get application => widget.application;

  Future<void> _withdraw() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Withdraw application?',
      message:
          'Your application to ${application.projectTitle} will be withdrawn. '
          'You can apply again later while the project is open.',
      confirmLabel: 'Withdraw',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    final result = await ref
        .read(campusRepositoryProvider)
        .withdrawApplication(uid, application.projectId);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (failure) => AppSnackbar.showError(context, failure.message),
      (_) => AppSnackbar.show(context, 'Application withdrawn.'),
    );
  }

  Future<void> _recordIncome() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    setState(() => _busy = true);
    final result = await ref
        .read(campusRepositoryProvider)
        .recordProjectIncome(uid, application.projectId);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (failure) => AppSnackbar.showError(context, failure.message),
      (updated) => AppSnackbar.showSuccess(
        context,
        '${updated.stipend.amount.asCurrency} recorded as income.',
      ),
    );
  }

  String get _timeline {
    final responded = application.respondedAt;
    switch (application.status) {
      case ApplicationStatus.pending:
        return 'Applied ${application.appliedAt.relativeDate}';
      case ApplicationStatus.accepted:
        return responded == null
            ? 'Accepted'
            : 'Accepted ${responded.relativeDate}';
      case ApplicationStatus.rejected:
        return responded == null
            ? 'Not selected'
            : 'Reviewed ${responded.relativeDate}';
      case ApplicationStatus.withdrawn:
        final updated = application.updatedAt;
        return updated == null
            ? 'Withdrawn'
            : 'Withdrawn ${updated.relativeDate}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              onTap:
                  () => context.pushNamed(
                    RouteNames.projectDetail,
                    pathParameters: {'id': application.projectId},
                  ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          application.projectTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '$_timeline  |  ${application.selectionMode.displayName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  StatusBadge(
                    label: application.status.displayName,
                    status: application.status.badge,
                  ),
                ],
              ),
            ),
            if (application.message.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  application.message,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium,
                ),
              ),
            ],
            if (application.skills.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final skill in application.skills)
                    Chip(
                      label: Text(skill),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      labelStyle: context.textTheme.labelSmall,
                    ),
                ],
              ),
            ],
            if (application.stipend.isPaid) ...[
              const SizedBox(height: AppSpacing.md),
              _StipendRow(application: application),
            ],
            if (application.canRecordIncome) ...[
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                text: 'Record stipend as income',
                icon: Icons.add_card_outlined,
                isLoading: _busy,
                onPressed: _recordIncome,
              ),
            ],
            if (application.canWithdraw) ...[
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                text: 'Withdraw application',
                icon: Icons.undo_rounded,
                isLoading: _busy,
                onPressed: _withdraw,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StipendRow extends StatelessWidget {
  final Application application;

  const _StipendRow({required this.application});

  @override
  Widget build(BuildContext context) {
    final recorded = application.incomeRecorded;
    final Color accent;
    final IconData icon;
    final String text;
    if (recorded) {
      accent = context.appColors.success;
      icon = Icons.check_circle_rounded;
      text = 'Income recorded: ${application.stipend.label}';
    } else if (application.isAccepted) {
      accent = context.appColors.income;
      icon = Icons.payments_outlined;
      text = 'Stipend ${application.stipend.label} not yet in your ledger';
    } else {
      accent = context.colorScheme.onSurfaceVariant;
      icon = Icons.payments_outlined;
      text = 'Stipend ${application.stipend.label}';
    }
    return Row(
      children: [
        Icon(icon, size: 18, color: accent),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              color: accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
