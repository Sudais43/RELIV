import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ThemeModeProvider extends ChangeNotifier {
  static const String _themeModeKey = 'theme_mode';

  ThemeMode _themeMode = ThemeMode.system;

  ThemeModeProvider() {
    _loadThemeMode();
  }

  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;

    final settingsBox = Hive.box('settings');
    await settingsBox.put(_themeModeKey, _serialize(mode));

    notifyListeners();
  }

  void _loadThemeMode() {
    final settingsBox = Hive.box('settings');
    final rawValue = settingsBox.get(_themeModeKey);
    _themeMode = _deserialize(rawValue as String?);
  }

  String _serialize(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  ThemeMode _deserialize(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
