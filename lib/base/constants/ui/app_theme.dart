import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';

abstract final class AppTheme {
  const AppTheme._();

  static const fontFamily = 'Urbanist';

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colors = AppColors.current;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.primary500,
        brightness: brightness,
      ).copyWith(
        primary: colors.primary500,
        error: colors.error,
        surface: colors.otherWhite,
        onSurface: colors.greyscale900,
      ),
      scaffoldBackgroundColor: colors.otherWhite,
      splashColor: colors.primary500.withValues(alpha: .06),
      highlightColor: Colors.transparent,
      dividerColor: colors.greyscale200,
      tabBarTheme: TabBarThemeData(
        indicatorColor: colors.primary500,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: colors.greyscale200,
        dividerHeight: 1,
        labelStyle: AppTextStyles.bodyLargeBold.copyWith(color: colors.primary500),
        unselectedLabelStyle: AppTextStyles.bodyLargeSemiBold.copyWith(color: colors.greyscale500),
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(width: 3, color: colors.primary500),
          borderRadius: BorderRadius.circular(100),
        ),
      ),
    );
  }
}
