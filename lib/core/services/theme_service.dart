import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:test_app/core/constants/storage_constants.dart';
import 'package:test_app/core/utils/app_logger.dart';

/// Service to manage and persist application theme mode (light, dark, or system).
class ThemeService extends ChangeNotifier {
  ThemeService(this._settingsBox);
  final Box<dynamic> _settingsBox;

  /// Get the current theme mode saved in settings.
  ThemeMode get themeMode {
    final mode =
        _settingsBox.get(StorageConstants.keyThemeMode, defaultValue: 'system')
            as String;

    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  /// Check if the theme is dark.
  bool get isDarkMode => themeMode == ThemeMode.dark;

  /// Updates and persists the theme mode selection.
  Future<void> updateThemeMode(ThemeMode mode) async {
    String modeString;
    switch (mode) {
      case ThemeMode.light:
        modeString = 'light';
      case ThemeMode.dark:
        modeString = 'dark';
      case ThemeMode.system:
        modeString = 'system';
    }

    await _settingsBox.put(StorageConstants.keyThemeMode, modeString);
    AppLogger.info('Theme mode updated to $modeString');
    notifyListeners();
  }
}
