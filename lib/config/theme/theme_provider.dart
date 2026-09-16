import 'package:christone/services/local/preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  return PreferencesService();
});

/// The app-wide theme mode. Loaded from device preferences at start-up so the
/// first frame already uses the chosen theme, and kept in sync with the
/// signed-in user's `preferredTheme` profile field by [AuthNotifier] consumers.
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref.watch(preferencesServiceProvider));
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final PreferencesService _prefs;

  ThemeModeNotifier(this._prefs) : super(ThemeMode.system) {
    _load();
  }

  Future<void> _load() async {
    final stored = await _prefs.getThemeMode();
    final mode = parseThemeMode(stored);
    if (mode != state) state = mode;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == state) return;
    state = mode;
    await _prefs.setThemeMode(themeModeToString(mode));
  }

  /// Applies a stored profile preference without writing it back to the
  /// profile (used when a user signs in on a new device).
  Future<void> applyFromProfile(String? preferredTheme) async {
    if (preferredTheme == null) return;
    await setThemeMode(parseThemeMode(preferredTheme));
  }

  static ThemeMode parseThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
