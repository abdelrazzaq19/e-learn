import 'package:flutter_bloc_template/base/extension/svg_theme_extension.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/shared_view/common_app_bar.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:flutter_bloc_template/ui/profile/components/profile_avatar_widget.dart';
import 'package:gap/gap.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'components/profile_setting_list_view_widget.dart';

@RoutePage()
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      backgroundColor: AppColors.current.scaffoldColor,
      appBar: CommonAppBar(
        backgroundColor: AppColors.current.scaffoldColor,
        text: 'Profile',
        automaticallyImplyLeading: false,
        leadingWidth: 0,
        leadingIcon: LeadingIcon.none,
        centerTitle: false,
        actions: [
          IconButton(onPressed: () {}, icon: Assets.icons.moreCircleCurved.themed()),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Dimens.paddingHorizontalLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProfileAvatarWidget(),
            const Gap(Dimens.paddingVerticalLarge),
            const ProfileSettingListViewWidget(),
          ],
        ),
      ),
    );
  }
}
