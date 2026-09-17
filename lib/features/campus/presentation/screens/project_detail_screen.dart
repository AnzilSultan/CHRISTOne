import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/features/campus/domain/services/campus_rules.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/campus/presentation/widgets/campus_status.dart';
import 'package:christone/features/campus/presentation/widgets/detail_info_row.dart';
import 'package:christone/features/campus/presentation/widgets/eligibility_card.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/buttons/secondary_button.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProjectDetailScreen extends ConsumerWidget {
  final String projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(projectDetailProvider(projectId));

    return Scaffold(
      appBar: AppBar(title: const Text('Project')),
      body: SafeArea(
        child: projectAsync.when(
          loading:
              () => Padding(
                padding: AppSpacing.paddingAllLg,
                child: ShimmerLoading.detail(),
              ),
          error:
              (error, _) => ErrorState(
                error: error,
                onRetry: () => ref.invalidate(projectDetailProvider(projectId)),
              ),
          data: (project) => _ProjectBody(project: project),
        ),
      ),
      bottomNavigationBar: projectAsync.maybeWhen(
        data: (project) => _ApplyBar(project: project),
        orElse: () => null,
      ),
    );
  }
}

class _ProjectBody extends ConsumerWidget {
  final Project project;

  const _ProjectBody({required this.project});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final accepting = project.acceptsApplications();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  project.title,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusBadge(
                label: project.status.displayName,
                status: project.status.badge,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Chip(
                label: Text(project.category.displayName),
                visualDensity: VisualDensity.compact,
              ),
              Chip(
                avatar: const Icon(Icons.apartment_outlined, size: 16),
                label: Text(project.department),
                visualDensity: VisualDensity.compact,
              ),
              Chip(
                avatar: Icon(
                  project.isInstant
                      ? Icons.bolt_rounded
                      : Icons.rate_review_outlined,
                  size: 16,
                ),
                label: Text(project.selectionMode.displayName),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _StipendCard(stipend: project.stipend),
          const SizedBox(height: AppSpacing.lg),
          EligibilityCard(eligibility: project.eligibility, user: user),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'About the project'),
          const SizedBox(height: AppSpacing.sm),
          Text(project.description, style: context.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Team'),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${project.currentMembers} of ${project.teamSize} seats filled',
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                project.isFull ? 'Full' : '${project.seatsLeft} left',
                style: context.textTheme.labelLarge?.copyWith(
                  color:
                      project.isFull
                          ? context.appColors.warning
                          : context.appColors.success,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: AppRadius.borderRadiusFull,
            child: LinearProgressIndicator(
              value: project.fillRatio,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Timeline'),
          DetailInfoRow(
            icon: Icons.event_available_outlined,
            label: 'Apply by',
            value: project.applicationDeadline.formatted,
            valueColor: accepting ? null : context.colorScheme.onSurfaceVariant,
          ),
          DetailInfoRow(
            icon: Icons.play_circle_outline_rounded,
            label: 'Starts',
            value: project.startDate.formatted,
          ),
          if (project.endDate != null)
            DetailInfoRow(
              icon: Icons.flag_outlined,
              label: 'Ends',
              value: project.endDate!.formatted,
            ),
          if (project.requiredSkills.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(title: 'Skills you will use'),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final skill in project.requiredSkills)
                  Chip(
                    label: Text(skill),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Coordinator'),
          DetailInfoRow(
            icon: Icons.person_outline_rounded,
            label: 'Name',
            value:
                project.coordinatorName.isEmpty
                    ? 'Not listed'
                    : project.coordinatorName,
          ),
          if (project.coordinatorEmail.isNotEmpty)
            DetailInfoRow(
              icon: Icons.mail_outline_rounded,
              label: 'Email',
              value: project.coordinatorEmail,
            ),
          if (project.createdAt != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('Posted ${project.createdAt!.relativeDate}', style: muted),
          ],
        ],
      ),
    );
  }
}

class _StipendCard extends StatelessWidget {
  final Stipend stipend;

  const _StipendCard({required this.stipend});

  @override
  Widget build(BuildContext context) {
    final accent =
        stipend.isPaid
            ? context.appColors.income
            : context.colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(Icons.payments_outlined, color: accent),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Stipend',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  stipend.label,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
                if (stipend.isPaid) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Once accepted you can record it as income from My applications.',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom action: apply, or explain why applying is not possible, or show
/// the state of the student's existing application.
class _ApplyBar extends ConsumerWidget {
  final Project project;

  const _ApplyBar({required this.project});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final applicationAsync = ref.watch(
      applicationForProjectProvider(project.id),
    );

    final child = applicationAsync.when(
      loading:
          () => const PrimaryButton(
            text: 'Checking your application',
            isLoading: true,
          ),
      error:
          (error, _) => ErrorState(
            error: error,
            compact: true,
            onRetry:
                () => ref.invalidate(applicationForProjectProvider(project.id)),
          ),
      data: (application) {
        if (application != null && application.isActive) {
          return _ExistingApplication(application: application);
        }
        final blocker = CampusRules.applyBlocker(
          project: project,
          existing: application,
          yearOfStudy: user?.yearOfStudy,
          department: user?.department,
        );
        if (blocker != null) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                blocker,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const PrimaryButton(text: 'Applications unavailable'),
            ],
          );
        }
        final label =
            application != null && application.isWithdrawn
                ? 'Apply again'
                : project.isInstant
                ? 'Join this project'
                : 'Apply to join';
        return PrimaryButton(
          text: label,
          icon: project.isInstant ? Icons.bolt_rounded : Icons.send_rounded,
          onPressed:
              () => context.pushNamed(
                RouteNames.applicationForm,
                pathParameters: {'id': project.id},
              ),
        );
      },
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: child,
      ),
    );
  }
}

class _ExistingApplication extends StatelessWidget {
  final Application application;

  const _ExistingApplication({required this.application});

  String get _detail {
    switch (application.status) {
      case ApplicationStatus.pending:
        return 'Applied ${application.appliedAt.relativeDate}. Awaiting the coordinator\'s review.';
      case ApplicationStatus.accepted:
        return application.stipend.isPaid && !application.incomeRecorded
            ? 'You are on the team. Record your stipend from My applications.'
            : 'You are on the team.';
      case ApplicationStatus.rejected:
        return 'This application was not selected.';
      case ApplicationStatus.withdrawn:
        return 'You withdrew this application.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            StatusBadge(
              label: application.status.displayName,
              status: application.status.badge,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                _detail,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SecondaryButton(
          text: 'View my applications',
          icon: Icons.assignment_turned_in_outlined,
          onPressed: () => context.pushNamed(RouteNames.myApplications),
        ),
      ],
    );
  }
}
