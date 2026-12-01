import 'package:auto_route/auto_route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:flutter_bloc_template/di/di.dart';
import 'package:flutter_bloc_template/domain/entity/user/user_entity.dart';
import 'package:flutter_bloc_template/domain/use_case/user/listen_user_profile_stream_use_case.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:flutter_bloc_template/ui/profile/components/security_sheet.dart';
import 'package:flutter_bloc_template/ui/widgets/user_avatar_widget.dart';
import 'package:gap/gap.dart';

/// Kepala halaman profil: foto, nama, email, status akun, dan tombol edit.
class ProfileAvatarWidget extends StatelessWidget {
  const ProfileAvatarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: StreamBuilder<UserEntity>(
        stream: SL.get<ListenUserProfileStreamUseCase>().invoke(),
        initialData:
            LocalAuthService.instance.currentUser ?? UserEntity.defaultValue(),
        builder: (_, snapshot) {
          final user = snapshot.data ?? UserEntity.defaultValue();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () =>
                    AutoRouter.of(context).push(const EditProfileRoute()),
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.current.gradientBlue,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.current.otherWhite,
                        ),
                        child: UserAvatarWidget(
                            avatarUrl: user.avatar,
                            name: user.fullName,
                            size: 104),
                      ),
                    ),
                    Positioned(
                        bottom: 4,
                        right: 4,
                        child: Assets.icons.editSquare.svg(width: 30)),
                  ],
                ),
              ),
              const Gap(16),
              Text(
                user.fullName,
                style: AppTextStyles.h4Bold,
                textAlign: TextAlign.center,
              ),
              const Gap(4),
              Text(
                user.email,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.current.greyscale600),
                textAlign: TextAlign.center,
              ),
              const Gap(12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(
                    icon: Icons.school_outlined,
                    label: user.role.isEmpty ? 'Student' : user.role,
                    color: AppColors.current.primary500,
                    background: AppColors.current.primary100,
                  ),
                  _verification(context),
                  if (user.location.isNotEmpty)
                    _chip(
                      icon: Icons.location_on_outlined,
                      label: user.location,
                      color: AppColors.current.greyscale700,
                      background: AppColors.current.greyscale200,
                    ),
                ],
              ),
              const Gap(18),
              CommonButton(
                onPressed: () =>
                    AutoRouter.of(context).push(const EditProfileRoute()),
                title: 'Edit profile',
                size: CommonButtonSize.small,
                visibleShadow: false,
                backgroundColor: AppColors.current.primary100,
                titleColor: AppColors.current.primary500,
              ),
            ],
          );
        },
      ),
    );
  }

  /// Chip status verifikasi email. Kalau belum terverifikasi, bisa diketuk
  /// untuk membuka menu Security.
  Widget _verification(BuildContext context) {
    final verified = FirebaseAuth.instance.currentUser?.emailVerified ?? false;
    if (verified) {
      return _chip(
        icon: Icons.verified_rounded,
        label: 'Email verified',
        color: AppColors.current.primary500,
        background: AppColors.current.primary100,
      );
    }
    return _chip(
      icon: Icons.error_outline_rounded,
      label: 'Verify email',
      color: AppColors.current.error,
      background: AppColors.current.transparentRed,
      onTap: () => SecuritySheet.show(context),
    );
  }

  Widget _chip({
    required IconData icon,
    required String label,
    required Color color,
    required Color background,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
            color: background, borderRadius: BorderRadius.circular(100)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const Gap(6),
            Text(label,
                style: AppTextStyles.bodySmallSemiBold.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
