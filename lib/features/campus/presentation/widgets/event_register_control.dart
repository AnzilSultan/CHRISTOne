import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/event_registration.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/campus/presentation/widgets/campus_status.dart';
import 'package:christone/features/campus/presentation/widgets/confirm_dialog.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/buttons/secondary_button.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Register / registered / cancel control for one event, driven by the live
/// registration document. In [compact] mode (list cards) paid events hand
/// off to the detail screen so the student can decide about the fee.
class EventRegisterControl extends ConsumerStatefulWidget {
  final Event event;
  final bool compact;

  const EventRegisterControl({
    super.key,
    required this.event,
    this.compact = false,
  });

  @override
  ConsumerState<EventRegisterControl> createState() =>
      _EventRegisterControlState();
}

class _EventRegisterControlState extends ConsumerState<EventRegisterControl> {
  bool _busy = false;
  bool _recordFee = true;

  Event get event => widget.event;

  Future<void> _register() async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      AppSnackbar.showError(context, 'Please sign in to register for events.');
      return;
    }
    setState(() => _busy = true);
    final result = await ref
        .read(campusRepositoryProvider)
        .registerForEvent(user: user, eventId: event.id, recordFee: _recordFee);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (failure) => AppSnackbar.showError(context, failure.message),
      (registration) => AppSnackbar.showSuccess(
        context,
        registration.feeRecorded
            ? 'Registered. The entry fee was added to your expenses.'
            : 'You are registered for ${event.title}.',
      ),
    );
  }

  Future<void> _cancel() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Cancel registration?',
      message:
          'Your seat for ${event.title} will be released. '
          'Any entry fee already recorded stays in your ledger.',
      confirmLabel: 'Cancel registration',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    final result = await ref
        .read(campusRepositoryProvider)
        .cancelRegistration(uid, event.id);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (failure) => AppSnackbar.showError(context, failure.message),
      (_) => AppSnackbar.show(context, 'Registration cancelled.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final registrationAsync = ref.watch(registrationForEventProvider(event.id));
    return registrationAsync.when(
      loading:
          () => const PrimaryButton(
            text: 'Checking registration',
            isLoading: true,
          ),
      error:
          (error, _) => ErrorState(
            error: error,
            compact: true,
            onRetry:
                () => ref.invalidate(registrationForEventProvider(event.id)),
          ),
      data: (registration) {
        if (registration != null && registration.isActive) {
          return _RegisteredView(
            registration: registration,
            busy: _busy,
            onCancel: registration.canCancel() ? _cancel : null,
          );
        }
        final blocker = event.registrationBlocker();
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
              const PrimaryButton(text: 'Registration unavailable'),
            ],
          );
        }
        if (widget.compact && !event.isFree) {
          return PrimaryButton(
            text: 'View and register (${event.feeLabel})',
            icon: Icons.arrow_forward_rounded,
            onPressed:
                () => context.pushNamed(
                  RouteNames.eventDetail,
                  pathParameters: {'id': event.id},
                ),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.compact && !event.isFree)
              CheckboxListTile(
                value: _recordFee,
                onChanged:
                    _busy
                        ? null
                        : (value) => setState(() => _recordFee = value ?? true),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  'Record entry fee as an expense',
                  style: context.textTheme.bodyMedium,
                ),
                subtitle: Text(
                  '${event.feeLabel} will be added to your ledger.',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            PrimaryButton(
              text:
                  event.isFree
                      ? 'Register for free'
                      : 'Register (${event.feeLabel})',
              icon: Icons.how_to_reg_rounded,
              isLoading: _busy,
              onPressed: _register,
            ),
          ],
        );
      },
    );
  }
}

class _RegisteredView extends StatelessWidget {
  final EventRegistration registration;
  final bool busy;
  final VoidCallback? onCancel;

  const _RegisteredView({
    required this.registration,
    required this.busy,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final detail =
        registration.isPaid
            ? (registration.feeRecorded
                ? 'Entry fee recorded in your expenses.'
                : 'Entry fee not recorded in your ledger.')
            : 'Free event. See you there!';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            StatusBadge(
              label: registration.status.displayName,
              status: registration.status.badge,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                detail,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        if (onCancel != null) ...[
          const SizedBox(height: AppSpacing.sm),
          SecondaryButton(
            text: 'Cancel registration',
            icon: Icons.event_busy_rounded,
            isLoading: busy,
            onPressed: onCancel,
          ),
        ],
      ],
    );
  }
}
