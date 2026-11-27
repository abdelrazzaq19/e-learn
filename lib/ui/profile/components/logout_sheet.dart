import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:gap/gap.dart';

/// Confirmation sheet that signs the user out and returns to the welcome screen.
abstract final class LogoutSheet {
  static Future<void> show(BuildContext context) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const _LogoutSheetContent(),
    );
    if (confirmed != true) return;
    await LocalAuthService.instance.logout();
    if (!context.mounted) return;
    AutoRouter.of(context).replaceAll([const LetInRoute()]);
  }
}

class _LogoutSheetContent extends StatelessWidget {
  const _LogoutSheetContent();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.current.greyscale300,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const Gap(20),
              Text('Logout', style: AppTextStyles.h5Bold.copyWith(color: AppColors.current.error)),
              const Gap(12),
              Divider(color: AppColors.current.greyscale200),
              const Gap(12),
              Text('Are you sure you want to log out?', style: AppTextStyles.bodyXLargeSemiBold),
              const Gap(24),
              Row(
                children: [
                  Expanded(
                    child: CommonButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      title: 'Cancel',
                      visibleShadow: false,
                      backgroundColor: AppColors.current.primary100,
                      titleColor: AppColors.current.primary500,
                      fullWidth: true,
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: CommonButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      title: 'Yes, Logout',
                      fullWidth: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
