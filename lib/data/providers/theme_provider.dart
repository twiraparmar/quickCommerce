import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeBoxName = "themeBox";
  static const String _themeKey = "themeMode";

  late Box _box;


  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;
  /// Bool parameter to check if dark mode is active
  bool get isDarkMode {
    if (_themeMode == ThemeMode.system) {
      final brightness = WidgetsBinding.instance.window.platformBrightness;
      return brightness == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }

  ThemeProvider() {
    _loadTheme();
  }

  /// Load theme from Hive
  Future<void> _loadTheme() async {
    _box = await Hive.openBox(_themeBoxName);
    String? savedTheme = _box.get(_themeKey);
    if (savedTheme == "light") {
      _themeMode = ThemeMode.light;
    } else if (savedTheme == "dark") {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }
  /// Toggle and save theme
  void setTheme(ThemeMode mode) {
    _themeMode = mode;
    if (mode == ThemeMode.light) {
      _box.put(_themeKey, "light");
    } else if (mode == ThemeMode.dark) {
      _box.put(_themeKey, "dark");
    } else {
      _box.put(_themeKey, "system");
    }
    notifyListeners();
  }
}