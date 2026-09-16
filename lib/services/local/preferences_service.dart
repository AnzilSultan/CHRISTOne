import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  SharedPreferences? _prefs;

  static const String _keyThemeMode = 'theme_mode';
  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyLastSyncTime = 'last_sync_time';
  static const String _keyUserIdCache = 'user_id_cache';

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // Theme Mode
  Future<String?> getThemeMode() async {
    final p = await prefs;
    return p.getString(_keyThemeMode);
  }

  Future<void> setThemeMode(String mode) async {
    final p = await prefs;
    await p.setString(_keyThemeMode, mode);
  }

  // Onboarding
  Future<bool> getOnboardingCompleted() async {
    final p = await prefs;
    return p.getBool(_keyOnboardingCompleted) ?? false;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    final p = await prefs;
    await p.setBool(_keyOnboardingCompleted, completed);
  }

  // Last Sync Time
  Future<DateTime?> getLastSyncTime() async {
    final p = await prefs;
    final timestamp = p.getInt(_keyLastSyncTime);
    if (timestamp != null) {
      return DateTime.fromMillisecondsSinceEpoch(timestamp);
    }
    return null;
  }

  Future<void> setLastSyncTime(DateTime time) async {
    final p = await prefs;
    await p.setInt(_keyLastSyncTime, time.millisecondsSinceEpoch);
  }

  // User ID Cache
  Future<String?> getUserIdCache() async {
    final p = await prefs;
    return p.getString(_keyUserIdCache);
  }

  Future<void> setUserIdCache(String userId) async {
    final p = await prefs;
    await p.setString(_keyUserIdCache, userId);
  }

  Future<void> clearUserIdCache() async {
    final p = await prefs;
    await p.remove(_keyUserIdCache);
  }

  // Clear all
  Future<void> clearAll() async {
    final p = await prefs;
    await p.clear();
  }
}
