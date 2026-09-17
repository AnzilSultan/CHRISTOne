import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/campus/presentation/widgets/campus_status.dart';
import 'package:christone/features/campus/presentation/widgets/detail_info_row.dart';
import 'package:christone/features/campus/presentation/widgets/event_register_control.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EventDetailScreen extends ConsumerWidget {
  final String eventId;

  const EventDetailScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventAsync = ref.watch(eventDetailProvider(eventId));

    return Scaffold(
      appBar: AppBar(title: const Text('Event')),
      body: SafeArea(
        child: eventAsync.when(
          loading:
              () => Padding(
                padding: AppSpacing.paddingAllLg,
                child: ShimmerLoading.detail(),
              ),
          error:
              (error, _) => ErrorState(
                error: error,
                onRetry: () => ref.invalidate(eventDetailProvider(eventId)),
              ),
          data: (event) => _EventBody(event: event),
        ),
      ),
      bottomNavigationBar: eventAsync.maybeWhen(
        data:
            (event) => SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: EventRegisterControl(event: event),
              ),
            ),
        orElse: () => null,
      ),
    );
  }
}

class _EventBody extends StatelessWidget {
  final Event event;

  const _EventBody({required this.event});

  @override
  Widget build(BuildContext context) {
    final badge = event.availabilityBadge;
    final seatsLeft = event.seatsLeft;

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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: context.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _iconFor(event.category),
                      color: context.colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        event.category.displayName.toUpperCase(),
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    StatusBadge(label: badge.label, status: badge.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  event.title,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'by ${event.organizer}',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'Entry fee',
                  value: event.feeLabel,
                  color:
                      event.isFree
                          ? context.appColors.success
                          : context.appColors.expense,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _Stat(
                  label: seatsLeft == null ? 'Registered' : 'Seats left',
                  value:
                      seatsLeft == null
                          ? '${event.currentParticipants}'
                          : '$seatsLeft',
                  color:
                      event.isFull
                          ? context.appColors.warning
                          : context.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'When and where'),
          DetailInfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Date',
            value:
                event.endDate != null &&
                        !_sameDay(event.eventDate, event.endDate!)
                    ? '${event.eventDate.formatted} to ${event.endDate!.formatted}'
                    : '${event.eventDate.dayOfWeek}, ${event.eventDate.formatted}',
          ),
          if (event.timeLabel.isNotEmpty)
            DetailInfoRow(
              icon: Icons.schedule_outlined,
              label: 'Time',
              value: event.timeLabel,
            ),
          DetailInfoRow(
            icon: Icons.location_on_outlined,
            label: 'Venue',
            value: event.venue,
          ),
          if (event.campus.isNotEmpty)
            DetailInfoRow(
              icon: Icons.school_outlined,
              label: 'Campus',
              value: event.campus,
            ),
          if (event.registrationDeadline != null)
            DetailInfoRow(
              icon: Icons.event_available_outlined,
              label: 'Register by',
              value: event.registrationDeadline!.formattedDateTime,
              valueColor:
                  event.deadlinePassed() ? context.appColors.warning : null,
            ),
          DetailInfoRow(
            icon: Icons.groups_outlined,
            label: 'Participants',
            value: event.participantsLabel,
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'About this event'),
          const SizedBox(height: AppSpacing.sm),
          Text(
            event.description.isEmpty
                ? 'No description provided.'
                : event.description,
            style: context.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static IconData _iconFor(EventCategory category) {
    switch (category) {
      case EventCategory.workshop:
        return Icons.build_outlined;
      case EventCategory.seminar:
        return Icons.record_voice_over_outlined;
      case EventCategory.cultural:
        return Icons.theater_comedy_outlined;
      case EventCategory.hackathon:
        return Icons.code_rounded;
      case EventCategory.sports:
        return Icons.sports_soccer_outlined;
      case EventCategory.communityLunch:
        return Icons.lunch_dining_rounded;
    }
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
