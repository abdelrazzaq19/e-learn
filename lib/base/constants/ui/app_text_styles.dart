import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';

import 'app_theme.dart';

abstract final class AppTextStyles {
  const AppTextStyles._();

  static const _baseTextStyle = TextStyle(fontFamily: AppTheme.fontFamily);

  static TextStyle get h1Bold => _baseTextStyle.copyWith(letterSpacing: -1.0, height: 1.2, fontWeight: FontWeight.w700, fontSize: 48, color: AppColors.current.greyscale900);
  static TextStyle get h2Bold => _baseTextStyle.copyWith(letterSpacing: -0.8, height: 1.2, fontWeight: FontWeight.w700, fontSize: 40, color: AppColors.current.greyscale900);
  static TextStyle get h3Bold => _baseTextStyle.copyWith(letterSpacing: -0.5, height: 1.25, fontWeight: FontWeight.w700, fontSize: 32, color: AppColors.current.greyscale900);
  static TextStyle get h4Bold => _baseTextStyle.copyWith(letterSpacing: -0.3, height: 1.3, fontWeight: FontWeight.w700, fontSize: 24, color: AppColors.current.greyscale900);
  static TextStyle get h5Bold => _baseTextStyle.copyWith(letterSpacing: -0.2, height: 1.3, fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.current.greyscale900);
  static TextStyle get h6Bold => _baseTextStyle.copyWith(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.current.greyscale900);

  static TextStyle get bodyXLargeBold =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.current.greyscale900);
  static TextStyle get bodyXLargeSemiBold =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.current.greyscale900);
  static TextStyle get bodyXLargeMedium =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w500, fontSize: 18, color: AppColors.current.greyscale900);
  static TextStyle get bodyXLargeRegular =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w400, fontSize: 18, color: AppColors.current.greyscale900);

  static TextStyle get bodyLargeBold =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.current.greyscale900);
  static TextStyle get bodyLargeSemiBold =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.current.greyscale900);
  static TextStyle get bodyLargeMedium =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w500, fontSize: 16, color: AppColors.current.greyscale900);
  static TextStyle get bodyLargeRegular =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w400, fontSize: 16, color: AppColors.current.greyscale900);

  static TextStyle get bodyMediumBold =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.current.greyscale900);
  static TextStyle get bodyMediumSemiBold =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.current.greyscale900);
  static TextStyle get bodyMedium => _baseTextStyle.copyWith(fontWeight: FontWeight.w500, fontSize: 14, color: AppColors.current.greyscale900);
  static TextStyle get bodyMediumRegular =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w400, fontSize: 14, color: AppColors.current.greyscale900);

  static TextStyle get bodySmallBold =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.current.greyscale900);
  static TextStyle get bodySmallSemiBold =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.current.greyscale900);
  static TextStyle get bodySmallMedium =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w500, fontSize: 12, color: AppColors.current.greyscale900);
  static TextStyle get bodySmallRegular =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w400, fontSize: 12, color: AppColors.current.greyscale900);

  static TextStyle get bodyXSmallBold =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w700, fontSize: 10, color: AppColors.current.greyscale900);
  static TextStyle get bodyXSmallSemiBold =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w600, fontSize: 10, color: AppColors.current.greyscale900);
  static TextStyle get bodyXSmallMedium =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w500, fontSize: 10, color: AppColors.current.greyscale900);
  static TextStyle get bodyXSmallRegular =>
      _baseTextStyle.copyWith(fontWeight: FontWeight.w400, fontSize: 10, color: AppColors.current.greyscale900);
}

extension CustomTextStyleExtension on TextStyle {
  TextStyle withPrimaryColor() {
    return copyWith(color: AppColors.current.primary500);
  }

  TextStyle withWhiteColor() {
    return copyWith(color: AppColors.current.onPrimary);
  }
}
