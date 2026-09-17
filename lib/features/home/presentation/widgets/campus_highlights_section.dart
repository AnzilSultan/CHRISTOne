import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/home/presentation/widgets/home_card.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The next upcoming events and projects currently accepting applications.
class CampusHighlightsSection extends ConsumerWidget {
  const CampusHighlightsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highlights = ref.watch(homeCampusHighlightsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Campus highlights',
          actionLabel: 'See all',
          onAction: () => context.go('/campus'),
        ),
        const SizedBox(height: AppSpacing.sm),
        highlights.when(
          loading: () => ShimmerLoading.list(count: 2),
          error: (e, _) => HomeCard(
            child: ErrorState(
              error: e,
              compact: true,
              onRetry: () {
                ref.invalidate(upcomingEventsProvider);
                ref.invalidate(allProjectsProvider);
              },
            ),
          ),
          data: (data) {
            if (data.isEmpty) {
              return HomeCard(
                child: EmptyState(
                  icon: Icons.school_outlined,
                  message: 'No upcoming events or open projects right now. New opportunities '
                      'will appear here as soon as they are posted.',
                  actionLabel: 'Browse campus',
                  onAction: () => context.go('/campus'),
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SubHeading('Upcoming events'),
                const SizedBox(height: AppSpacing.xs),
                if (data.upcomingEvents.isEmpty)
                  const HomeInlineNote('No upcoming events scheduled.')
                else
                  HomeCard(
                    child: Column(
                      children: [
                        for (var i = 0; i < data.upcomingEvents.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          _EventRow(event: data.upcomingEvents[i]),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                const _SubHeading('Open projects'),
                const SizedBox(height: AppSpacing.xs),
                if (data.openProjects.isEmpty)
                  const HomeInlineNote('No projects are accepting applications right now.')
                else
                  HomeCard(
                    child: Column(
                      children: [
                        for (var i = 0; i < data.openProjects.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          _ProjectRow(project: data.openProjects[i]),
                        ],
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SubHeading extends StatelessWidget {
  final String text;

  const _SubHeading(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.textTheme.labelLarge?.copyWith(color: context.colorScheme.onSurfaceVariant),
    );
  }
}

class _EventRow extends StatelessWidget {
  final Event event;

  const _EventRow({required this.event});

  @override
  Widget build(BuildContext context) {
    final details = [event.timeLabel, event.venue].where((s) => s.trim().isNotEmpty).join(' · ');

    return InkWell(
      onTap: () => context.goNamed(RouteNames.eventDetail, pathParameters: {'id': event.id}),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          children: [
            _DateBox(date: event.eventDate),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              event.isFree ? 'Free' : event.entryFee.asCurrency,
              style: context.textTheme.labelLarge?.copyWith(
                color: event.isFree ? context.appColors.success : context.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  final DateTime date;

  const _DateBox({required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: context.colorScheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Column(
        children: [
          Text(
            '${date.day}',
            style: context.textTheme.titleMedium?.copyWith(
              color: context.colorScheme.primary,
              fontWeight: FontWeight.bold,
              height: 1.1,
            ),
          ),
          Text(
            date.formattedShort.split(' ').last.toUpperCase(),
            style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.primary),
          ),
        ],
      ),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  final Project project;

  const _ProjectRow({required this.project});

  @override
  Widget build(BuildContext context) {
    final stipend = project.stipend;
    final stipendLabel = stipend.isPaid ? '${stipend.amount.asCurrency} ${stipend.type.label}' : 'Unpaid';

    return InkWell(
      onTap: () => context.goNamed(RouteNames.projectDetail, pathParameters: {'id': project.id}),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: context.appColors.info.withValues(alpha: context.isDarkMode ? 0.22 : 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.work_outline_rounded, color: context.appColors.info, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Apply by ${project.applicationDeadline.formattedShort} · ${project.department}',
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
            Flexible(
              child: Text(
                stipendLabel,
                maxLines: 2,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelMedium?.copyWith(
                  color: stipend.isPaid ? context.appColors.income : context.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
