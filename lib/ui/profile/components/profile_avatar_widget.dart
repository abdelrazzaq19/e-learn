import 'package:flutter_bloc_template/ui/widgets/user_avatar_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/di/di.dart';
import 'package:flutter_bloc_template/domain/entity/user/user_entity.dart';
import 'package:flutter_bloc_template/domain/use_case/user/listen_user_profile_stream_use_case.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:gap/gap.dart';

class ProfileAvatarWidget extends StatelessWidget {
  const ProfileAvatarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: StreamBuilder<UserEntity>(
        stream: SL.get<ListenUserProfileStreamUseCase>().invoke(),
        initialData: UserEntity.defaultValue(),
        builder: (_, snapshot) {
          final user = snapshot.data;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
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
                      child: UserAvatarWidget(avatarUrl: user!.avatar, name: user.fullName, size: 108),
                    ),
                  ),
                  Positioned(bottom: 4, right: 4, child: Assets.icons.editSquare.svg(width: 30)),
                ],
              ),
              const Gap(16),
              Text(user.fullName, style: AppTextStyles.h4Bold),
              const Gap(4),
              Text(
                user.email,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.current.greyscale600),
              )
            ],
          );
        },
      ),
    );
  }
}
