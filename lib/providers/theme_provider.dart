import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  String get themeModeName {
    return _themeMode == ThemeMode.dark ? 'Dark' : 'Light';
  }

  Future<void> setThemeMode(String mode) async {
    if (mode == 'Dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.light;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', mode);
    notifyListeners();
  }

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString('theme') ?? 'Light';
    // call setThemeMode to ensure notifyListeners() and write consistency
    await setThemeMode(savedTheme);
  }
}
