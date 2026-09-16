import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';

class MyApplicationsScreen extends ConsumerWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Applications')),
        body: const Center(child: Text('Please log in to view your applications.')),
      );
    }

    final applicationsAsync = ref.watch(myApplicationsProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Applications'),
      ),
      body: applicationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (applications) {
          if (applications.isEmpty) {
            return const EmptyState(
              icon: Icons.assignment_turned_in_outlined,
              title: 'No Applications Yet',
              message: 'You have not applied to any campus projects yet. Browse available projects and apply!',
            );
          }

          return ListView.separated(
            padding: AppSpacing.edgeInsetsAllNormal,
            itemCount: applications.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.normal),
            itemBuilder: (context, index) {
              final app = applications[index];
              return _ApplicationCard(application: app, userId: user.uid);
            },
          );
        },
      ),
    );
  }
}

class _ApplicationCard extends ConsumerWidget {
  final Application application;
  final String userId;

  const _ApplicationCard({required this.application, required this.userId});

  BadgeStatus _getBadgeStatus(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.applied:
        return BadgeStatus.open;
      case ApplicationStatus.underReview:
      case ApplicationStatus.pending:
        return BadgeStatus.pending;
      case ApplicationStatus.selected:
      case ApplicationStatus.accepted:
        return BadgeStatus.accepted;
      case ApplicationStatus.notSelected:
      case ApplicationStatus.rejected:
        return BadgeStatus.rejected;
    }
  }

  String _getStatusLabel(ApplicationStatus status) {
    return status.displayName.toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 0,
      color: context.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: context.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    application.projectTitle,
                    style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                StatusBadge(
                  label: _getStatusLabel(application.status),
                  status: _getBadgeStatus(application.status),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              'Applied on ${application.appliedAt.formatted}',
              style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.normal),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              width: double.infinity,
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Application Note:',
                    style: context.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    application.message,
                    style: context.textTheme.bodyMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (application.status == ApplicationStatus.pending) ...[
              const SizedBox(height: AppSpacing.normal),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Withdraw Application?'),
                        content: const Text('Are you sure you want to withdraw this application?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Withdraw')),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      final result = await ref
                          .read(campusRepositoryProvider)
                          .cancelApplication(userId, application.id);
                      result.fold(
                        (f) => AppSnackbar.showError(context, f.message),
                        (_) => AppSnackbar.showSuccess(context, 'Application withdrawn successfully'),
                      );
                    }
                  },
                  icon: const Icon(Icons.close, size: 16, color: Colors.red),
                  label: const Text('Withdraw Application', style: TextStyle(color: Colors.red)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
