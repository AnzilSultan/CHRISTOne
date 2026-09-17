import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/campus/presentation/widgets/campus_status.dart';
import 'package:christone/features/campus/presentation/widgets/event_card.dart';
import 'package:christone/features/campus/presentation/widgets/event_register_control.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/cards/gradient_card.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CommunityLunchScreen extends ConsumerWidget {
  const CommunityLunchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lunches = ref.watch(communityLunchEventsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Community Lunch')),
      body: SafeArea(
        child: lunches.when(
          loading:
              () => Padding(
                padding: AppSpacing.paddingAllLg,
                child: ShimmerLoading.list(),
              ),
          error:
              (error, _) => ErrorState(
                error: error,
                onRetry: () => ref.invalidate(upcomingEventsProvider),
              ),
          data:
              (items) => ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                children: [
                  _Hero(next: items.isEmpty ? null : items.first),
                  const SizedBox(height: AppSpacing.lg),
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: AppSpacing.xl),
                      child: EmptyState(
                        icon: Icons.lunch_dining_outlined,
                        title: 'No lunch scheduled',
                        message:
                            'Upcoming community lunches will appear here as soon as they are announced.',
                      ),
                    )
                  else ...[
                    Text(
                      'Upcoming lunches (${items.length})',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (var i = 0; i < items.length; i++) ...[
                      _LunchCard(event: items[i]),
                      if (i < items.length - 1)
                        const SizedBox(height: AppSpacing.md),
                    ],
                  ],
                ],
              ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final Event? next;

  const _Hero({required this.next});

  @override
  Widget build(BuildContext context) {
    final upcoming = next;
    return GradientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.lunch_dining_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Community Lunch',
                  style: context.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Shared meals that bring students, faculty and staff to one table. '
            'Register for a lunch to reserve your plate.',
            style: context.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
          if (upcoming != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const Icon(Icons.event_rounded, color: Colors.white, size: 18),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Next: ${upcoming.eventDate.dayOfWeek}, ${upcoming.eventDate.formattedShort}'
                    '${upcoming.timeLabel.isEmpty ? '' : ' - ${upcoming.timeLabel}'}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _LunchCard extends StatelessWidget {
  final Event event;

  const _LunchCard({required this.event});

  @override
  Widget build(BuildContext context) {
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final badge = event.availabilityBadge;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EventDateBox(date: event.eventDate),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(event.eventDate.dayOfWeek, style: muted),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                StatusBadge(label: badge.label, status: badge.status),
              ],
            ),
            if (event.description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                event.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            _Line(
              icon: Icons.schedule_outlined,
              text: event.timeLabel,
              style: muted,
            ),
            const SizedBox(height: AppSpacing.xxs),
            _Line(
              icon: Icons.location_on_outlined,
              text: event.venue,
              style: muted,
            ),
            const SizedBox(height: AppSpacing.xxs),
            _Line(
              icon: Icons.groups_outlined,
              text: '${event.participantsLabel}  |  ${event.feeLabel}',
              style: muted,
            ),
            const SizedBox(height: AppSpacing.md),
            EventRegisterControl(event: event, compact: true),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final IconData icon;
  final String text;
  final TextStyle? style;

  const _Line({required this.icon, required this.text, this.style});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        Icon(icon, size: 14, color: context.colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}
