import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/errors/failures.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';

/// Consistent error presentation with an optional retry action.
///
/// Pass either a [Failure] (its friendly message is shown) or any error object
/// (a generic message is shown; technical detail is never rendered).
class ErrorState extends StatelessWidget {
  final Object? error;
  final String? message;
  final VoidCallback? onRetry;
  final bool compact;

  const ErrorState({
    super.key,
    this.error,
    this.message,
    this.onRetry,
    this.compact = false,
  });

  String _resolveMessage() {
    if (message != null) return message!;
    final e = error;
    if (e is Failure) return e.message;
    if (e is AsyncErrorWrapper) return e.message;
    return 'Something went wrong while loading. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    final text = _resolveMessage();

    if (compact) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: context.colorScheme.error),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                text,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: context.colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Unable to load',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              text,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton.tonalIcon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Wraps a message thrown through an AsyncValue so [ErrorState] can show it.
class AsyncErrorWrapper implements Exception {
  final String message;
  const AsyncErrorWrapper(this.message);

  @override
  String toString() => message;
}
