import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:flutter_bloc_template/base/extension/svg_theme_extension.dart';
import 'package:flutter_bloc_template/base/theme/theme_controller.dart';
import 'package:flutter_bloc_template/ui/profile/components/appearance_sheet.dart';
import 'package:flutter_bloc_template/ui/profile/components/logout_sheet.dart';
import 'package:gap/gap.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';

class ProfileSettingListViewWidget extends StatelessWidget {
  const ProfileSettingListViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _item(
          onTap: () {
            AutoRouter.of(context).push(const EditProfileRoute());
          },
          label: 'Edit Profile',
          icon: Assets.icons.profileCurved.svg(),
        ),
        _item(
            onTap: () =>
                AutoRouter.of(context).push(const SettingNotificationRoute()),
            label: 'Notification',
            icon: Assets.icons.notificationCurved.svg()),
        _item(
            onTap: () =>
                AutoRouter.of(context).push(const SettingPaymentRoute()),
            label: 'Payment',
            icon: Assets.icons.walletCurved.svg()),
        _item(
            onTap: () {},
            label: 'Security',
            icon: Assets.icons.shieldDoneCurved.svg()),
        _item(
          onTap: () =>
              AutoRouter.of(context).push(const SettingNotificationRoute()),
          label: 'Language',
          icon: Assets.icons.moreCircleCurved.svg(),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('English (US)',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.current.greyscale600)),
              const Gap(20),
              Assets.icons.arrowRight2.themed(color: AppColors.current.greyscale500),
            ],
          ),
        ),
        _item(
          onTap: () => AppearanceSheet.show(context),
          label: 'Appearance',
          icon: Assets.icons.showCurved.svg(),
          trailing: AnimatedBuilder(
            animation: ThemeController.instance,
            builder: (_, __) => Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(ThemeController.instance.preference.label,
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.current.greyscale600)),
                const Gap(12),
                Assets.icons.arrowRight2.themed(
                    width: 20,
                    height: 20,
                    color: AppColors.current.greyscale500),
              ],
            ),
          ),
        ),
        _item(
            onTap: () {},
            label: 'Privacy Policy',
            icon: Assets.icons.lockCurved.svg()),
        _item(
            onTap: () => AutoRouter.of(context).push(const HelpCenterRoute()),
            label: 'Help Center',
            icon: Assets.icons.infoSquareCurved.svg()),
        _item(
            onTap: () {},
            label: 'Invite Friends',
            icon: Assets.icons.usersCurve.svg()),
        _item(
          onTap: () => LogoutSheet.show(context),
          label: 'Logout',
          iconBackground: AppColors.current.transparentRed,
          iconColor: AppColors.current.error,
          labelStyle: AppTextStyles.bodyLargeBold
              .copyWith(color: AppColors.current.error),
          icon: Assets.icons.logoutCurved.svg(
              colorFilter: ColorFilter.mode(
            AppColors.current.error,
            BlendMode.srcIn,
          )),
          trailing: const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _item({
    required VoidCallback? onTap,
    required String label,
    required Widget icon,
    Widget? trailing,
    TextStyle? labelStyle,
    Color? iconBackground,
    Color? iconColor,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.current.otherWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.current.greyscale200),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: iconBackground ?? AppColors.current.primary100,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: FittedBox(
                        child: ColorFiltered(
                          colorFilter: ColorFilter.mode(
                              iconColor ?? AppColors.current.primary500,
                              BlendMode.srcIn),
                          child: icon,
                        ),
                      ),
                    ),
                  ),
                  const Gap(16),
                  Expanded(
                    child: Text(label, style: labelStyle ?? AppTextStyles.bodyLargeBold),
                  ),
                ],
              ),
            ),
            const Gap(12),
            trailing ??
                Assets.icons.arrowRight2.themed(
                    width: 20,
                    height: 20,
                    color: AppColors.current.greyscale500),
          ],
        ),
      ),
    );
  }
}
