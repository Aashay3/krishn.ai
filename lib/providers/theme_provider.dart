import 'package:flutter/material.dart';
import '../services/storage_service.dart';

/// Provider for managing app theme (light/dark mode)
class ThemeProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();

  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  /// Initialize theme provider and load saved preference
  Future<void> init() async {
    await _storageService.init();
    _isDarkMode = await _storageService.loadThemeMode();
    notifyListeners();
  }

  /// Toggle between light and dark mode
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    await _storageService.saveThemeMode(_isDarkMode);
  }

  /// Set theme mode explicitly
  Future<void> setTheme(bool isDark) async {
    if (_isDarkMode != isDark) {
      _isDarkMode = isDark;
      notifyListeners();
      await _storageService.saveThemeMode(_isDarkMode);
    }
  }

  /// Set to light mode
  Future<void> setLightMode() async {
    await setTheme(false);
  }

  /// Set to dark mode
  Future<void> setDarkMode() async {
    await setTheme(true);
  }
}
