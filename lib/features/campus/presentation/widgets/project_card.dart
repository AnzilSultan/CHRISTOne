import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/features/campus/presentation/widgets/campus_status.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProjectCard extends StatelessWidget {
  final Project project;

  const ProjectCard({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final accepting = project.acceptsApplications();
    final seatsText =
        project.isFull
            ? 'Team full'
            : '${project.seatsLeft} of ${project.teamSize} seats left';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap:
            () => context.pushNamed(
              RouteNames.projectDetail,
              pathParameters: {'id': project.id},
            ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      project.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleMedium?.copyWith(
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
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${project.category.displayName}  |  ${project.department}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                project.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                children: [
                  _Meta(icon: Icons.group_outlined, text: seatsText),
                  _Meta(
                    icon: Icons.payments_outlined,
                    text: project.stipend.label,
                    color:
                        project.stipend.isPaid
                            ? context.appColors.income
                            : null,
                  ),
                  _Meta(
                    icon: Icons.event_outlined,
                    text:
                        accepting
                            ? 'Apply by ${project.applicationDeadline.formattedShort}'
                            : project.status.displayName,
                    color:
                        accepting ? null : context.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              if (project.isInstant && accepting) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: context.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    'Instant enrolment',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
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

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const _Meta({required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    final effective = color ?? context.colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: effective),
        const SizedBox(width: AppSpacing.xs),
        Text(
          text,
          style: context.textTheme.labelMedium?.copyWith(
            color: effective,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
