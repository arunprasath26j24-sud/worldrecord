import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists app appearance, notification, and sound preferences offline.
class SettingsService extends ChangeNotifier {
  static const _themeModeKey = 'lexivo_settings_theme_mode';
  static const _notificationsKey = 'lexivo_settings_notifications_enabled';
  static const _soundEnabledKey = 'lexivo_settings_sound_enabled';
  static const _soundVolumeKey = 'lexivo_settings_sound_volume';

  ThemeMode _themeMode = ThemeMode.system;
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  double _soundVolume = 0.8;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get soundEnabled => _soundEnabled;
  double get soundVolume => _soundVolume;

  /// Loads saved preferences from local storage.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final modeName = prefs.getString(_themeModeKey);
    _themeMode = switch (modeName) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _notificationsEnabled = prefs.getBool(_notificationsKey) ?? true;
    _soundEnabled = prefs.getBool(_soundEnabledKey) ?? true;
    _soundVolume = (prefs.getDouble(_soundVolumeKey) ?? 0.8).clamp(0.0, 1.0);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    if (_notificationsEnabled == enabled) return;
    _notificationsEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    if (_soundEnabled == enabled) return;
    _soundEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundEnabledKey, enabled);
  }

  Future<void> setSoundVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    if ((_soundVolume - clamped).abs() < 0.001) return;
    _soundVolume = clamped;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_soundVolumeKey, clamped);
  }
}
