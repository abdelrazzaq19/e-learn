import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';

enum CommonButtonSize { small, medium, large }

class CommonButton extends StatelessWidget {
  const CommonButton({
    super.key,
    required this.onPressed,
    required this.title,
    this.size = CommonButtonSize.medium,
    this.enable = true,
    this.fullWidth = false,
    this.loading = false,
    this.visibleShadow = true,
    this.backgroundColor,
    this.titleColor,
  });

  final String title;
  final VoidCallback onPressed;
  final CommonButtonSize size;
  final bool enable;
  final bool fullWidth;
  final bool loading;
  final bool visibleShadow;
  final Color? backgroundColor;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final showShadow = visibleShadow && enable;
    final child = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        boxShadow: !showShadow
            ? null
            : [
                BoxShadow(
                  offset: const Offset(0, 8),
                  blurRadius: 20,
                  color: AppColors.current.primary500.withValues(alpha: .28),
                ),
              ],
      ),
      child: TextButton(
        onPressed: () {
          if (!enable || loading) return;
          onPressed.call();
        },
        style: TextButton.styleFrom(
          backgroundColor: _backgroundColor(),
          foregroundColor: _getTitleColor(),
          padding: _padding(),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        ),
        child: loading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4, color: _getTitleColor()),
              )
            : Text(
                title,
                textAlign: TextAlign.center,
                style: _textStyle().copyWith(color: _getTitleColor()),
              ),
      ),
    );
    return fullWidth ? ConstrainedBox(constraints: const BoxConstraints(minWidth: double.infinity), child: child) : child;
  }

  EdgeInsets _padding() {
    return switch (size) {
      CommonButtonSize.small => const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      CommonButtonSize.medium => const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      CommonButtonSize.large => const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
    };
  }

  TextStyle _textStyle() {
    return size == CommonButtonSize.small ? AppTextStyles.bodyMediumBold : AppTextStyles.bodyLargeBold;
  }

  Color _backgroundColor() {
    if (!enable || !visibleShadow) return backgroundColor ?? AppColors.current.disableButton;
    return backgroundColor ?? AppColors.current.primary500;
  }

  Color _getTitleColor() {
    return titleColor ?? AppColors.current.onPrimary;
  }
}
