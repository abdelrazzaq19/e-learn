import 'package:auto_route/auto_route.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/extension/svg_theme_extension.dart';
import 'package:flutter_bloc_template/base/locale/locale_controller.dart';
import 'package:flutter_bloc_template/base/theme/theme_controller.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:flutter_bloc_template/ui/profile/components/appearance_sheet.dart';
import 'package:flutter_bloc_template/ui/profile/components/logout_sheet.dart';
import 'package:flutter_bloc_template/ui/profile/components/privacy_policy_sheet.dart';
import 'package:flutter_bloc_template/ui/profile/components/security_sheet.dart';
import 'package:gap/gap.dart';

/// Menu profil dikelompokkan seperti aplikasi pada umumnya:
/// Account, Preferences, Support, lalu Logout.
class ProfileSettingListViewWidget extends StatelessWidget {
  const ProfileSettingListViewWidget({super.key});

  /// Samakan dengan `version` di pubspec.yaml.
  static const _appVersion = '1.0.0';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section('Account', [
          _Row(
            label: 'Edit Profile',
            icon: Assets.icons.profileCurved.svg(),
            onTap: () => AutoRouter.of(context).push(const EditProfileRoute()),
          ),
          _Row(
            label: 'Notification',
            icon: Assets.icons.notificationCurved.svg(),
            onTap: () =>
                AutoRouter.of(context).push(const SettingNotificationRoute()),
          ),
          _Row(
            label: 'Payment',
            icon: Assets.icons.walletCurved.svg(),
            onTap: () =>
                AutoRouter.of(context).push(const SettingPaymentRoute()),
          ),
          _Row(
            label: 'Security',
            icon: Assets.icons.shieldDoneCurved.svg(),
            onTap: () => SecuritySheet.show(context),
          ),
        ]),
        const Gap(22),
        _section('Preferences', [
          _Row(
            label: 'Language',
            icon: Assets.icons.moreCircleCurved.svg(),
            valueBuilder: () => AnimatedBuilder(
              animation: LocaleController.instance,
              builder: (_, __) => Text(
                LocaleController.instance.language.label,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.current.greyscale600),
              ),
            ),
            onTap: () =>
                AutoRouter.of(context).push(const SettingLanguageRoute()),
          ),
          _Row(
            label: 'Appearance',
            icon: Assets.icons.showCurved.svg(),
            valueBuilder: () => AnimatedBuilder(
              animation: ThemeController.instance,
              builder: (_, __) => Text(
                ThemeController.instance.preference.label,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.current.greyscale600),
              ),
            ),
            onTap: () => AppearanceSheet.show(context),
          ),
        ]),
        const Gap(22),
        _section('Support', [
          _Row(
            label: 'Help Center',
            icon: Assets.icons.infoSquareCurved.svg(),
            onTap: () => AutoRouter.of(context).push(const HelpCenterRoute()),
          ),
          _Row(
            label: 'Privacy Policy',
            icon: Assets.icons.lockCurved.svg(),
            onTap: () => PrivacyPolicySheet.show(context),
          ),
          _Row(
            label: 'Invite Friends',
            icon: Assets.icons.usersCurve.svg(),
            onTap: () => _invite(context),
          ),
        ]),
        const Gap(22),
        _logout(context),
        const Gap(20),
        Center(
          child: Text(
            'LMS App · v$_appVersion',
            style: AppTextStyles.bodySmallSemiBold
                .copyWith(color: AppColors.current.greyscale500),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Aksi
  // ---------------------------------------------------------------------------

  Future<void> _invite(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(const ClipboardData(
      text:
          'Hey! I am learning on LMS App. Join me and pick up a new skill today.',
    ));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
          content:
              Text('Invitation message copied. Paste it to your friends!')));
  }

  // ---------------------------------------------------------------------------
  // Tampilan
  // ---------------------------------------------------------------------------

  Widget _section(String title, List<_Row> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title,
            style: AppTextStyles.bodyMediumBold
                .copyWith(color: AppColors.current.greyscale600),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.current.otherWhite,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.current.greyscale200),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                rows[i],
                if (i != rows.length - 1)
                  Divider(
                      height: 1,
                      indent: 72,
                      endIndent: 16,
                      color: AppColors.current.greyscale200),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _logout(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => LogoutSheet.show(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.current.transparentRed,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.current.otherWhite.withValues(alpha: .6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: SizedBox(
                width: 22,
                height: 22,
                child: FittedBox(
                  child: Assets.icons.logoutCurved.svg(
                    colorFilter: ColorFilter.mode(
                        AppColors.current.error, BlendMode.srcIn),
                  ),
                ),
              ),
            ),
            const Gap(16),
            Expanded(
              child: Text(
                'Logout',
                style: AppTextStyles.bodyLargeBold
                    .copyWith(color: AppColors.current.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu baris menu di dalam kartu grup.
class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.icon,
    required this.onTap,
    this.value,
    this.valueBuilder,
  });

  final String label;
  final Widget icon;
  final VoidCallback onTap;

  /// Teks kecil di sisi kanan, misalnya bahasa yang dipilih.
  final String? value;

  /// Alternatif [value] untuk nilai yang bisa berubah.
  final Widget Function()? valueBuilder;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.current.primary100,
                borderRadius: BorderRadius.circular(14),
              ),
              child: SizedBox(
                width: 22,
                height: 22,
                child: FittedBox(
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(
                        AppColors.current.primary500, BlendMode.srcIn),
                    child: icon,
                  ),
                ),
              ),
            ),
            const Gap(16),
            Expanded(child: Text(label, style: AppTextStyles.bodyLargeBold)),
            if (valueBuilder != null) ...[
              valueBuilder!(),
              const Gap(10),
            ] else if (value != null) ...[
              Text(
                value!,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.current.greyscale600),
              ),
              const Gap(10),
            ],
            Assets.icons.arrowRight2.themed(
              width: 20,
              height: 20,
              color: AppColors.current.greyscale500,
            ),
          ],
        ),
      ),
    );
  }
}
