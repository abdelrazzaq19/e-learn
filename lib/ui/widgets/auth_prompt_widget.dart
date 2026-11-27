import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';

class AuthPromptWidget extends StatelessWidget {
  final String message;
  final String actionText;
  final VoidCallback onActionTap;

  const AuthPromptWidget({
    super.key,
    required this.message,
    required this.actionText,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: AppTextStyles.bodyLargeRegular.copyWith(color: AppColors.current.greyscale600),
            children: [
              TextSpan(text: '$message '),
              TextSpan(
                text: actionText,
                style: AppTextStyles.bodyLargeBold.copyWith(color: AppColors.current.primary500),
                recognizer: TapGestureRecognizer()..onTap = onActionTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
