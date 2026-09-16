import 'package:shared_preferences/shared_preferences.dart';

/// Device-local conveniences only (theme). Anything about the user's account
/// lives in Firestore under users/{uid}, never here.
class PreferencesService {
  SharedPreferences? _prefs;

  static const String _keyThemeMode = 'theme_mode';
  static const String _keyNotificationsRead = 'read_notification_ids';

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<String?> getThemeMode() async {
    final p = await prefs;
    return p.getString(_keyThemeMode);
  }

  Future<void> setThemeMode(String mode) async {
    final p = await prefs;
    await p.setString(_keyThemeMode, mode);
  }

  Future<void> clearLocalReadState() async {
    final p = await prefs;
    await p.remove(_keyNotificationsRead);
  }
}
