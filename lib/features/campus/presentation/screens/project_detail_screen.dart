import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/shared/widgets/avatars/user_avatar.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:christone/config/router/route_names.dart';
import '../providers/campus_provider.dart';

class ProjectDetailScreen extends ConsumerWidget {
  final String projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(projectDetailProvider(projectId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Details'),
      ),
      body: projectAsync.when(
        data: (project) {
          final progress = project.teamSize > 0 ? project.currentMembers / project.teamSize : 0.0;
          
          return SingleChildScrollView(
            padding: AppSpacing.edgeInsetsAllNormal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        project.title,
                        style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    StatusBadge(
                      label: project.status.name.toUpperCase(),
                      status: project.isOpen ? BadgeStatus.open : BadgeStatus.closed,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.small),
                Wrap(
                  spacing: 8.0,
                  children: [
                    Chip(
                      label: Text(project.category.toUpperCase()),
                      backgroundColor: context.colorScheme.primaryContainer,
                      labelStyle: TextStyle(color: context.colorScheme.onPrimaryContainer),
                    ),
                    Chip(
                      avatar: const Icon(Icons.apartment, size: 16),
                      label: Text(project.department),
                      backgroundColor: context.colorScheme.surfaceContainerHighest,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.large),

                // Eligibility Card
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: context.colorScheme.primaryContainer.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.colorScheme.primary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.verified_outlined, color: context.colorScheme.primary, size: 24),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Eligibility Criteria',
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: context.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              project.eligibility,
                              style: context.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.large),
                
                const SectionHeader(title: 'Creator'),
                const SizedBox(height: AppSpacing.small),
                Row(
                  children: [
                    const UserAvatar(size: 40),
                    const SizedBox(width: AppSpacing.normal),
                    Text(
                      project.creatorName,
                      style: context.textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.large),

                const SectionHeader(title: 'Description'),
                const SizedBox(height: AppSpacing.small),
                Text(
                  project.description,
                  style: context.textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.large),

                const SectionHeader(title: 'Required Skills'),
                const SizedBox(height: AppSpacing.small),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: project.requiredSkills.map((skill) => Chip(
                    label: Text(skill),
                  )).toList(),
                ),
                const SizedBox(height: AppSpacing.large),

                const SectionHeader(title: 'Team Progress'),
                const SizedBox(height: AppSpacing.small),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${project.currentMembers} Members'),
                    Text('Capacity: ${project.teamSize}'),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(5),
                ),
                const SizedBox(height: AppSpacing.large),

                const SectionHeader(title: 'Timeline & Deadlines'),
                const SizedBox(height: AppSpacing.small),
                Text('Start Date: ${project.startDate.formatted}'),
                if (project.endDate != null)
                  Text('End Date: ${project.endDate!.formatted}'),
                if (project.applicationDeadline != null)
                  Text(
                    'Application Deadline: ${project.applicationDeadline!.formatted}',
                    style: TextStyle(color: context.appColors.warning, fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
      bottomNavigationBar: projectAsync.whenData((project) {
        if (!project.isOpen) return const SizedBox.shrink();
        
        return Padding(
          padding: AppSpacing.edgeInsetsAllNormal,
          child: PrimaryButton(
            text: 'Apply to Join',
            onPressed: () {
              context.pushNamed(
                RouteNames.applicationForm, 
                pathParameters: {'id': project.id},
                queryParameters: {'title': project.title},
              );
            },
          ),
        );
      }).valueOrNull,
    );
  }
}
