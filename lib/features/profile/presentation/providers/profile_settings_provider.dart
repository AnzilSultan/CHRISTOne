import 'package:christone/config/theme/theme_provider.dart';
import 'package:christone/core/errors/failures.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef ProfileUpdater = Future<Failure?> Function(Map<String, dynamic> fields);

/// Optimistic notification preferences for the Settings screen.
///
/// The state is the value the user just chose while the write is in flight
/// (null when nothing is pending). Once the live profile reports the same
/// value the override is dropped; on failure it is dropped immediately so the
/// switches roll back to what Firestore holds.
final notificationPrefsControllerProvider = StateNotifierProvider.autoDispose<
    NotificationPrefsController, NotificationPrefs?>((ref) {
  final controller = NotificationPrefsController(
    ref.read(authProvider.notifier).updateProfile,
  );
  ref.listen<AppUser?>(
    currentUserProvider,
    (_, user) => controller.reconcile(user?.notificationPrefs),
  );
  return controller;
});

/// The preferences to render: the pending optimistic value if any, else the
/// live profile value.
final effectiveNotificationPrefsProvider = Provider.autoDispose<NotificationPrefs>((ref) {
  final pending = ref.watch(notificationPrefsControllerProvider);
  final stored = ref.watch(currentUserProvider.select((u) => u?.notificationPrefs));
  return pending ?? stored ?? const NotificationPrefs();
});

class NotificationPrefsController extends StateNotifier<NotificationPrefs?> {
  final ProfileUpdater _updateProfile;

  NotificationPrefsController(this._updateProfile) : super(null);

  /// Applies [next] immediately and persists it. Returns the failure (null on
  /// success); the caller shows the error feedback.
  Future<Failure?> save(NotificationPrefs next) async {
    state = next;
    final failure = await _updateProfile({'notificationPrefs': next.toMap()});
    if (failure != null && mounted && state == next) state = null;
    return failure;
  }

  /// Drops the optimistic value once the live profile has caught up.
  void reconcile(NotificationPrefs? stored) {
    if (state != null && stored == state) state = null;
  }
}

/// Persists a theme choice: applies it app-wide first so the change is
/// instant, then stores it on the profile so other devices follow. Reverts the
/// app theme when the profile write fails and returns that failure.
final themePreferenceControllerProvider = Provider<ThemePreferenceController>((ref) {
  return ThemePreferenceController(ref);
});

class ThemePreferenceController {
  final Ref _ref;

  ThemePreferenceController(this._ref);

  Future<Failure?> setThemeMode(ThemeMode mode) async {
    final themeNotifier = _ref.read(themeModeProvider.notifier);
    final previous = _ref.read(themeModeProvider);
    if (mode == previous) return null;

    await themeNotifier.setThemeMode(mode);
    final failure = await _ref.read(authProvider.notifier).updateProfile({
      'preferredTheme': ThemeModeNotifier.themeModeToString(mode),
    });
    if (failure != null) await themeNotifier.setThemeMode(previous);
    return failure;
  }
}
