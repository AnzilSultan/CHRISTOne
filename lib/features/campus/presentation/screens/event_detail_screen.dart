import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import '../providers/campus_provider.dart';

class EventDetailScreen extends ConsumerStatefulWidget {
  final String eventId;

  const EventDetailScreen({super.key, required this.eventId});

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  bool _isRegistering = false;

  @override
  Widget build(BuildContext context) {
    final eventAsync = ref.watch(eventDetailProvider(widget.eventId));
    final user = ref.watch(authProvider).user;
    final isRegisteredAsync = user != null
        ? ref.watch(isEventRegisteredProvider((eventId: widget.eventId, userId: user.uid)))
        : const AsyncData(false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {},
          ),
        ],
      ),
      body: eventAsync.when(
        data: (event) {
          final isRegistered = isRegisteredAsync.valueOrNull ?? false;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
                  color: context.colorScheme.tertiaryContainer,
                  child: event.imageUrl != null
                      ? Image.network(event.imageUrl!, fit: BoxFit.cover)
                      : Icon(
                          Icons.event,
                          size: 80,
                          color: context.colorScheme.onTertiaryContainer,
                        ),
                ),
                Padding(
                  padding: AppSpacing.edgeInsetsAllNormal,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              event.title,
                              style: context.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          StatusBadge(
                            label: isRegistered
                                ? 'REGISTERED'
                                : (event.isRegistrationOpen ? 'OPEN' : 'CLOSED'),
                            status: isRegistered
                                ? BadgeStatus.accepted
                                : (event.isRegistrationOpen ? BadgeStatus.open : BadgeStatus.closed),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.small),
                      Chip(
                        label: Text(event.category.toUpperCase()),
                        backgroundColor: context.colorScheme.secondaryContainer,
                      ),
                      const SizedBox(height: AppSpacing.large),
                      
                      const SectionHeader(title: 'Date & Time'),
                      const SizedBox(height: AppSpacing.small),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 20, color: context.colorScheme.primary),
                          const SizedBox(width: AppSpacing.small),
                          Text(event.eventDate.formatted, style: context.textTheme.bodyLarge),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.large),

                      const SectionHeader(title: 'Location'),
                      const SizedBox(height: AppSpacing.small),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 20, color: context.colorScheme.primary),
                          const SizedBox(width: AppSpacing.small),
                          Text(event.venue, style: context.textTheme.bodyLarge),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.large),

                      const SectionHeader(title: 'Organizer'),
                      const SizedBox(height: AppSpacing.small),
                      Text(event.organizer, style: context.textTheme.bodyLarge),
                      const SizedBox(height: AppSpacing.large),

                      const SectionHeader(title: 'About Event'),
                      const SizedBox(height: AppSpacing.small),
                      Text(
                        event.description,
                        style: context.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: AppSpacing.large),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Entry Fee', style: context.textTheme.titleMedium),
                          Text(
                            event.entryFee != null && event.entryFee! > 0 ? '\$${event.entryFee}' : 'FREE',
                            style: context.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: event.entryFee == null || event.entryFee == 0 ? context.appColors.success : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.small),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Participants', style: context.textTheme.titleMedium),
                          Text(
                            event.maxParticipants != null ? '${event.currentParticipants} / ${event.maxParticipants}' : '${event.currentParticipants}',
                            style: context.textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
      bottomNavigationBar: eventAsync.whenData((event) {
        if (!event.isRegistrationOpen) return const SizedBox.shrink();
        final isRegistered = isRegisteredAsync.valueOrNull ?? false;
        
        return Padding(
          padding: AppSpacing.edgeInsetsAllNormal,
          child: PrimaryButton(
            text: isRegistered ? 'Already Registered' : 'Register Now',
            isLoading: _isRegistering,
            onPressed: isRegistered || _isRegistering
                ? null
                : () async {
                    if (user == null) {
                      AppSnackbar.showError(context, 'Please log in to register for events');
                      return;
                    }

                    setState(() => _isRegistering = true);
                    final result = await ref
                        .read(campusRepositoryProvider)
                        .registerForEvent(event.id, user.uid);

                    setState(() => _isRegistering = false);

                    result.fold(
                      (f) => AppSnackbar.showError(context, f.message),
                      (_) {
                        AppSnackbar.showSuccess(context, 'Successfully registered for ${event.title}!');
                        ref.invalidate(isEventRegisteredProvider);
                        ref.invalidate(eventDetailProvider(widget.eventId));
                      },
                    );
                  },
          ),
        );
      }).valueOrNull,
    );
  }
}
