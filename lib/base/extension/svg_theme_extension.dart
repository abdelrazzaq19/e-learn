import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';

/// Draws a single-color SVG icon in a theme-aware color (works in dark mode).
extension ThemedSvgGenImage on SvgGenImage {
  Widget themed({double? width, double? height, Color? color}) {
    return svg(
      width: width,
      height: height,
      colorFilter: ColorFilter.mode(color ?? AppColors.current.greyscale900, BlendMode.srcIn),
    );
  }
}
