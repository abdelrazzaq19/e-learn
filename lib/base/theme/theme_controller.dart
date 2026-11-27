import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';

enum AppThemePreference {
  system('System default'),
  light('Light'),
  dark('Dark');

  const AppThemePreference(this.label);

  final String label;
}

/// Holds the user's appearance choice, swaps the active color palette and
/// persists the choice on the device.
class ThemeController extends ChangeNotifier {
  ThemeController._();

  static final ThemeController instance = ThemeController._();

  static const _storageKey = 'app_theme_preference';

  AppThemePreference _preference = AppThemePreference.light;

  AppThemePreference get preference => _preference;

  bool get isDark => switch (_preference) {
        AppThemePreference.dark => true,
        AppThemePreference.light => false,
        AppThemePreference.system =>
          WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark,
      };

  ThemeMode get themeMode => isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_storageKey);
      _preference = AppThemePreference.values.firstWhere(
        (e) => e.name == saved,
        orElse: () => AppThemePreference.light,
      );
    } catch (_) {
      _preference = AppThemePreference.light;
    }
    _applyPalette();
  }

  Future<void> setPreference(AppThemePreference value) async {
    if (value == _preference) return;
    _preference = value;
    _applyPalette();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, value.name);
    } catch (_) {}
  }

  void onPlatformBrightnessChanged() {
    if (_preference != AppThemePreference.system) return;
    _applyPalette();
    notifyListeners();
  }

  void _applyPalette() {
    AppThemeSetting.currentAppThemeType = isDark ? AppThemeType.dark : AppThemeType.light;
    AppColors.current = isDark ? AppColors.darkAppColor : AppColors.defaultAppColor;
  }
}
