import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore(this._prefs);

  static const _modsDirKey = 'bonelab.mods_dir';
  static const _localeKey = 'app.locale';
  static const _themeKey = 'app.theme';

  final SharedPreferences _prefs;

  String? _modsDir;
  Locale? _locale;
  ThemeMode _themeMode = ThemeMode.dark;

  static const supportedLocales = [
    Locale('en', 'GB'),
    Locale('zh', 'Hans'),
    Locale('ru'),
    Locale('ga'),
  ];

  String? get modsDir => _modsDir;
  Locale? get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get needsSetup => _modsDir == null || _modsDir!.isEmpty;

  void restore() {
    _modsDir = _prefs.getString(_modsDirKey);
    final code = _prefs.getString(_localeKey);
    _locale = code == null || code.isEmpty ? null : _parseLocale(code);
    _themeMode = switch (_prefs.getString(_themeKey)) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
    notifyListeners();
  }

  Locale? _parseLocale(String code) {
    final parts = code.split('_');
    return Locale(parts[0], parts.length > 1 ? parts[1] : null);
  }

  Future<void> setModsDir(String dir) async {
    _modsDir = dir;
    await _prefs.setString(_modsDirKey, dir);
    notifyListeners();
  }

  Future<void> setLocale(Locale? locale) async {
    _locale = locale;
    if (locale == null) {
      await _prefs.remove(_localeKey);
    } else {
      final code = locale.countryCode == null
          ? locale.languageCode
          : '${locale.languageCode}_${locale.countryCode}';
      await _prefs.setString(_localeKey, code);
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString(_themeKey, switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
      ThemeMode.dark => 'dark',
    });
    notifyListeners();
  }
}
