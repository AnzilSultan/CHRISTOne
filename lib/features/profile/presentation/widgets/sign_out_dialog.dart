import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/services/firebase/fcm_service.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Confirms, removes this device's push token and signs out.
///
/// On success the router reacts to the auth change and shows the login screen,
/// so nothing navigates here. On failure the error is shown as a snackbar and
/// the user stays signed in.
Future<void> confirmSignOut(BuildContext context, WidgetRef ref) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Sign out?'),
      content: const Text('You will need to sign in again to see your budget, meals and campus updates.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out')),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final uid = ref.read(currentUidProvider);
  if (uid != null) {
    await ref.read(fcmServiceProvider).clearToken(uid);
  }
  if (!context.mounted) return;

  final signedOut = await ref.read(authProvider.notifier).signOut();
  if (signedOut || !context.mounted) return;

  final message = ref.read(authProvider).errorMessage ?? 'Could not sign out. Please try again.';
  AppSnackbar.showError(context, message);
}
