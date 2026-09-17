import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/campus/domain/entities/event_registration.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/campus/presentation/widgets/campus_status.dart';
import 'package:christone/features/campus/presentation/widgets/confirm_dialog.dart';
import 'package:christone/features/campus/presentation/widgets/event_card.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/buttons/secondary_button.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MyRegistrationsScreen extends ConsumerWidget {
  const MyRegistrationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registrations = ref.watch(myRegistrationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My registrations')),
      body: SafeArea(
        child: registrations.when(
          loading:
              () => Padding(
                padding: AppSpacing.paddingAllLg,
                child: ShimmerLoading.list(),
              ),
          error:
              (error, _) => ErrorState(
                error: error,
                onRetry: () => ref.invalidate(myRegistrationsProvider),
              ),
          data: (items) {
            if (items.isEmpty) {
              return EmptyState(
                icon: Icons.confirmation_number_outlined,
                title: 'No registrations yet',
                message: 'Events you register for will show up here.',
                actionLabel: 'Browse events',
                onAction: () => context.goNamed(RouteNames.campus),
              );
            }
            final active = items
                .where((r) => r.isActive)
                .toList(growable: false);
            final past = items
                .where((r) => !r.isActive)
                .toList(growable: false);
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              children: [
                if (active.isNotEmpty) ...[
                  _GroupLabel('Upcoming (${active.length})'),
                  for (final registration in active) ...[
                    _RegistrationCard(registration: registration),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
                if (past.isNotEmpty) ...[
                  if (active.isNotEmpty) const SizedBox(height: AppSpacing.sm),
                  _GroupLabel('Cancelled (${past.length})'),
                  for (final registration in past) ...[
                    _RegistrationCard(registration: registration),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  final String text;

  const _GroupLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: context.textTheme.labelLarge?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _RegistrationCard extends ConsumerStatefulWidget {
  final EventRegistration registration;

  const _RegistrationCard({required this.registration});

  @override
  ConsumerState<_RegistrationCard> createState() => _RegistrationCardState();
}

class _RegistrationCardState extends ConsumerState<_RegistrationCard> {
  bool _busy = false;

  EventRegistration get registration => widget.registration;

  Future<void> _cancel() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Cancel registration?',
      message:
          'Your seat for ${registration.eventTitle} will be released. '
          'Any entry fee already recorded stays in your ledger.',
      confirmLabel: 'Cancel registration',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    final result = await ref
        .read(campusRepositoryProvider)
        .cancelRegistration(uid, registration.eventId);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (failure) => AppSnackbar.showError(context, failure.message),
      (_) => AppSnackbar.show(context, 'Registration cancelled.'),
    );
  }

  String get _feeText {
    if (!registration.isPaid) return 'Free event';
    final fee = registration.entryFee.asCurrency;
    return registration.feeRecorded
        ? '$fee fee recorded as expense'
        : '$fee fee (not in ledger)';
  }

  @override
  Widget build(BuildContext context) {
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final isPast = registration.eventDate.isBefore(DateTime.now().startOfDay);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap:
            () => context.pushNamed(
              RouteNames.eventDetail,
              pathParameters: {'id': registration.eventId},
            ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EventDateBox(date: registration.eventDate),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          registration.eventTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${registration.eventDate.dayOfWeek}, ${registration.eventDate.formatted}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                        if (registration.venue.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            registration.venue,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: muted,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  StatusBadge(
                    label:
                        isPast && registration.isActive
                            ? 'Attended'
                            : registration.status.displayName,
                    status:
                        isPast && registration.isActive
                            ? BadgeStatus.completed
                            : registration.status.badge,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(
                    registration.isPaid
                        ? Icons.receipt_long_outlined
                        : Icons.money_off_csred_outlined,
                    size: 16,
                    color:
                        registration.isPaid && registration.feeRecorded
                            ? context.appColors.expense
                            : context.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      _feeText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ),
                  Text(
                    'Registered ${registration.registeredAt.relativeDate}',
                    style: muted,
                  ),
                ],
              ),
              if (registration.canCancel()) ...[
                const SizedBox(height: AppSpacing.sm),
                SecondaryButton(
                  text: 'Cancel registration',
                  icon: Icons.event_busy_rounded,
                  isLoading: _busy,
                  onPressed: _cancel,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
