import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/domain/entity/course/mentor_entity.dart';
import 'package:flutter_bloc_template/ui/widgets/mentor/mentor_profile_sheet.dart';
import 'package:flutter_bloc_template/ui/widgets/person_avatar_widget.dart';
import 'package:flutter_bloc_template/ui/widgets/section_header_widget.dart';
import 'package:gap/gap.dart';

class HomeTopMentorsWidget extends StatelessWidget {
  const HomeTopMentorsWidget({super.key, required this.items});

  final List<MentorEntity> items;

  static const double _avatarSize = 62;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeaderWidget(title: 'Top Mentors'),
        const Gap(Dimens.paddingVertical),
        SizedBox(
          height: 124,
          child: ListView.separated(
            separatorBuilder: (_, __) => const Gap(Dimens.paddingHorizontal),
            itemCount: items.length,
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) => _item(context, items[index]),
          ),
        )
      ],
    );
  }

  Widget _item(BuildContext context, MentorEntity item) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => MentorProfileSheet.show(context, item),
      child: SizedBox(
        width: 84,
        child: Column(
          children: [
            PersonAvatarWidget(
              name: item.name,
              avatarUrl: item.avatarUrl,
              size: _avatarSize,
              showRing: true,
            ),
            const Gap(8),
            Text(
              item.name,
              style: AppTextStyles.bodyMediumSemiBold,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const Gap(2),
            Text(
              item.title,
              style: AppTextStyles.bodyXSmallMedium
                  .copyWith(color: AppColors.current.greyscale600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
