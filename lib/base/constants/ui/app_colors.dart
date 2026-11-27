import 'package:material_ui/material_ui.dart';

class AppColors {
  final Color primary500;
  final Color primary400;
  final Color primary300;
  final Color primary200;
  final Color primary100;

  final Color secondary500;
  final Color secondary400;
  final Color secondary300;
  final Color secondary200;
  final Color secondary100;

  final Color success;
  final Color info;
  final Color warning;
  final Color error;
  final Color disable;
  final Color disableButton;

  final Color greyscale900;
  final Color greyscale800;
  final Color greyscale700;
  final Color greyscale600;
  final Color greyscale500;
  final Color greyscale400;
  final Color greyscale300;
  final Color greyscale200;
  final Color greyscale100;
  final Color greyscale50;

  final Color backgroundBlue;
  final Color backgroundGreen;
  final Color backgroundOrange;
  final Color backgroundPink;
  final Color backgroundYellow;
  final Color backgroundPurple;

  final Color transparentBlue;
  final Color transparentGreen;
  final Color transparentOrange;
  final Color transparentRed;
  final Color transparentYellow;
  final Color transparentCyan;

  final Color otherWhite;
  final Color onPrimary;

  final LinearGradient gradientBlue;
  final LinearGradient gradientYellow;
  final LinearGradient gradientGreen;
  final LinearGradient gradientOrange;
  final LinearGradient gradientRed;

  final Color scaffoldColor;

  static late AppColors current;

  AppColors({
    required this.primary500,
    required this.primary400,
    required this.primary300,
    required this.primary200,
    required this.primary100,
    required this.secondary500,
    required this.secondary400,
    required this.secondary300,
    required this.secondary200,
    required this.secondary100,
    required this.success,
    required this.info,
    required this.warning,
    required this.error,
    required this.disable,
    required this.disableButton,
    required this.greyscale900,
    required this.greyscale800,
    required this.greyscale700,
    required this.greyscale600,
    required this.greyscale500,
    required this.greyscale400,
    required this.greyscale300,
    required this.greyscale200,
    required this.greyscale100,
    required this.greyscale50,
    required this.backgroundBlue,
    required this.backgroundGreen,
    required this.backgroundOrange,
    required this.backgroundPink,
    required this.backgroundYellow,
    required this.backgroundPurple,
    required this.transparentBlue,
    required this.transparentGreen,
    required this.transparentOrange,
    required this.transparentRed,
    required this.transparentYellow,
    required this.transparentCyan,
    required this.otherWhite,
    required this.onPrimary,
    required this.scaffoldColor,
    required this.gradientBlue,
    required this.gradientGreen,
    required this.gradientOrange,
    required this.gradientYellow,
    required this.gradientRed,
  });

  static AppColors of(BuildContext context) {
    final appColor = Theme.of(context).appColor;

    current = appColor;

    return current;
  }

  static get defaultAppColor => AppColors(
        primary500: const Color(0xff3D5AF1),
        primary400: const Color(0xff6479F4),
        primary300: const Color(0xff8C9AF7),
        primary200: const Color(0xffB5BEFA),
        primary100: const Color(0xffEEF1FE),
        secondary500: const Color(0xffFFD300),
        secondary400: const Color(0xffFFDC33),
        secondary300: const Color(0xffFFE566),
        secondary200: const Color(0xffFFED99),
        secondary100: const Color(0xffFFFBE6),
        success: const Color(0xff22C55E),
        info: const Color(0xff3B82F6),
        warning: const Color(0xffF59E0B),
        error: const Color(0xffEF4444),
        disable: const Color(0xffCBD5E1),
        disableButton: const Color(0xffA5B2F8),
        greyscale900: const Color(0xff0F172A),
        greyscale800: const Color(0xff1E293B),
        greyscale700: const Color(0xff475569),
        greyscale600: const Color(0xff64748B),
        greyscale500: const Color(0xff94A3B8),
        greyscale400: const Color(0xffCBD5E1),
        greyscale300: const Color(0xffE2E8F0),
        greyscale200: const Color(0xffEDF1F7),
        greyscale100: const Color(0xffF4F6FA),
        greyscale50: const Color(0xffF8FAFC),
        backgroundBlue: const Color(0xffF3F6FF),
        backgroundGreen: const Color(0xffF2FFFC),
        backgroundOrange: const Color(0xffFFF8ED),
        backgroundPink: const Color(0xffFFF5F5),
        backgroundYellow: const Color(0xffFFFEE0),
        backgroundPurple: const Color(0xffFCF4FF),
        transparentBlue: const Color(0xff3D5AF1).withOpacity(.08),
        transparentGreen: const Color(0xff4CAF50).withOpacity(.08),
        transparentOrange: const Color(0xffFF9800).withOpacity(.08),
        transparentRed: const Color(0xffF75555).withOpacity(.08),
        transparentYellow: const Color(0xffFACC15).withOpacity(.08),
        transparentCyan: const Color(0xff3D5AF1).withOpacity(.08),
        otherWhite: const Color(0xffFFFFFF),
        onPrimary: const Color(0xffFFFFFF),
        scaffoldColor: const Color(0xffF6F7FB),
        gradientBlue: const LinearGradient(
          colors: [Color(0xff7088FF), Color(0xff3D5AF1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        gradientGreen: const LinearGradient(
          colors: [Color(0xff35DEBC), Color(0xff22BB9C)],
        ),
        gradientOrange: const LinearGradient(
          colors: [Color(0xffFFAB38), Color(0xffFB9400)],
        ),
        gradientYellow: const LinearGradient(
          colors: [Color(0xffFFE580), Color(0xffFACC15)],
        ),
        gradientRed: const LinearGradient(
          colors: [Color(0xffFF8A9B), Color(0xffFF4D67)],
        ),
      );


  static get darkAppColor => AppColors(
        primary500: const Color(0xff4F6BFF),
        primary400: const Color(0xff6F86FF),
        primary300: const Color(0xff93A5FF),
        primary200: const Color(0xff3A4B9C),
        primary100: const Color(0xff1D2757),
        secondary500: const Color(0xffFFD300),
        secondary400: const Color(0xffFFDC33),
        secondary300: const Color(0xffFFE566),
        secondary200: const Color(0xffFFED99),
        secondary100: const Color(0xff2B2713),
        success: const Color(0xff22C55E),
        info: const Color(0xff60A5FA),
        warning: const Color(0xffFBBF24),
        error: const Color(0xffF87171),
        disable: const Color(0xff475569),
        disableButton: const Color(0xff3A4780),
        greyscale900: const Color(0xffF1F5F9),
        greyscale800: const Color(0xffE2E8F0),
        greyscale700: const Color(0xffCBD5E1),
        greyscale600: const Color(0xffA3B1C6),
        greyscale500: const Color(0xff7A8AA3),
        greyscale400: const Color(0xff475569),
        greyscale300: const Color(0xff334155),
        greyscale200: const Color(0xff263043),
        greyscale100: const Color(0xff1B2336),
        greyscale50: const Color(0xff19202F),
        backgroundBlue: const Color(0xff17203A),
        backgroundGreen: const Color(0xff0F2A27),
        backgroundOrange: const Color(0xff2D2214),
        backgroundPink: const Color(0xff2E1B22),
        backgroundYellow: const Color(0xff2B2813),
        backgroundPurple: const Color(0xff261B33),
        transparentBlue: const Color(0xff4F6BFF).withOpacity(.16),
        transparentGreen: const Color(0xff4CAF50).withOpacity(.16),
        transparentOrange: const Color(0xffFF9800).withOpacity(.16),
        transparentRed: const Color(0xffF75555).withOpacity(.16),
        transparentYellow: const Color(0xffFACC15).withOpacity(.16),
        transparentCyan: const Color(0xff4F6BFF).withOpacity(.16),
        otherWhite: const Color(0xff131A2A),
        onPrimary: const Color(0xffFFFFFF),
        scaffoldColor: const Color(0xff0B1020),
        gradientBlue: const LinearGradient(
          colors: [Color(0xff6F86FF), Color(0xff4F6BFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        gradientGreen: const LinearGradient(
          colors: [Color(0xff35DEBC), Color(0xff22BB9C)],
        ),
        gradientOrange: const LinearGradient(
          colors: [Color(0xffFFAB38), Color(0xffFB9400)],
        ),
        gradientYellow: const LinearGradient(
          colors: [Color(0xffFFE580), Color(0xffFACC15)],
        ),
        gradientRed: const LinearGradient(
          colors: [Color(0xffFF8A9B), Color(0xffFF4D67)],
        ),
      );
}

enum AppThemeType { light, dark }

extension AppThemeDataExtension on ThemeData {
  static final Map<AppThemeType, AppColors> _appColorMap = {};

  void addAppColor(AppThemeType type, AppColors appColor) {
    _appColorMap[type] = appColor;
  }

  AppColors get appColor {
    final mapped = _appColorMap[AppThemeSetting.currentAppThemeType];
    if (mapped != null) return mapped;
    return AppThemeSetting.isDark ? AppColors.darkAppColor : AppColors.defaultAppColor;
  }
}

class AppThemeSetting {
  const AppThemeSetting._();
  static AppThemeType currentAppThemeType = AppThemeType.light;
  static bool get isDark => currentAppThemeType == AppThemeType.dark;
}
