import 'package:flutter_bloc_template/ui/widgets/user_avatar_widget.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc_template/base/extension/svg_theme_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/di/di.dart';
import 'package:flutter_bloc_template/domain/entity/user/user_entity.dart';
import 'package:flutter_bloc_template/domain/use_case/user/listen_user_profile_stream_use_case.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:gap/gap.dart';

class HomeAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBarWidget({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning 👋';
    if (hour < 17) return 'Good Afternoon 👋';
    return 'Good Evening 👋';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: Dimens.paddingHorizontalLarge),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: StreamBuilder<UserEntity>(
                  stream: SL.get<ListenUserProfileStreamUseCase>().invoke(),
                  builder: (_, snapshot) {
                    final user = snapshot.data ?? UserEntity.defaultValue();
                    return Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.current.primary200, width: 1.5),
                          ),
                          child: UserAvatarWidget(avatarUrl: user.avatar, name: user.fullName, size: 44),
                        ),
                        const Gap(14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _greeting(),
                                style: AppTextStyles.bodyMediumRegular.copyWith(color: AppColors.current.greyscale600),
                              ),
                              const Gap(2),
                              Text(
                                user.fullName,
                                style: AppTextStyles.h6Bold,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const Gap(12),
              _iconButton(
                Assets.icons.notificationCurved.themed(width: 22, height: 22),
                onTap: () => AutoTabsRouter.of(context).setActiveIndex(2),
              ),
              const Gap(10),
              _iconButton(Assets.icons.bookmarkCurved.themed(width: 22, height: 22)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconButton(Widget icon, {VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: _iconBox(icon),
    );
  }

  Widget _iconBox(Widget icon) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.current.greyscale200),
      ),
      child: icon,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(76);
}
