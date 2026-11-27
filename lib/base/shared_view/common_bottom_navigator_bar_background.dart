import 'package:material_ui/material_ui.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';

class CommonBottomNavigatorBarBackground extends StatelessWidget {
  const CommonBottomNavigatorBarBackground({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
    this.visibleBorder = true,
  });

  final Widget child;
  final EdgeInsets? padding;
  final Color? backgroundColor;
  final bool visibleBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.current.otherWhite,
          border: visibleBorder ? Border(top: BorderSide(color: AppColors.current.greyscale200)) : null,
          boxShadow: [
            BoxShadow(
              color: const Color(0xff0F172A).withValues(alpha: .05),
              blurRadius: 20,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          minimum: padding ?? const EdgeInsets.only(bottom: 16).copyWith(top: 12),
          child: child,
        ));
  }
}
