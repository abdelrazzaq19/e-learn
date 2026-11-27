import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/shared_view/common_image_view.dart';
import 'package:flutter_bloc_template/domain/entity/course/mentor_entity.dart';
import 'package:flutter_bloc_template/ui/widgets/section_header_widget.dart';
import 'package:gap/gap.dart';

class HomeTopMentorsWidget extends StatelessWidget {
  const HomeTopMentorsWidget({super.key, required this.items});

  final List<MentorEntity> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeaderWidget(title: 'Top Mentors'),
        const Gap(Dimens.paddingVertical),
        SizedBox(
          height: 108,
          child: ListView.separated(
            separatorBuilder: (_, __) => const Gap(Dimens.paddingHorizontal),
            itemCount: items.length,
            scrollDirection: Axis.horizontal,
            itemBuilder: (_, index) => _item(items[index]),
          ),
        )
      ],
    );
  }

  Widget _item(MentorEntity item) {
    return SizedBox(
      width: 76,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.current.primary200, width: 1.5),
            ),
            child: _avatar(item),
          ),
          const Gap(8),
          Text(
            item.name,
            style: AppTextStyles.bodyMediumSemiBold,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _avatar(MentorEntity item) {
    if (item.avatarUrl.isEmpty) {
      final initial = item.name.isEmpty ? '?' : item.name.substring(0, 1).toUpperCase();
      return CircleAvatar(
        radius: 30,
        backgroundColor: AppColors.current.primary100,
        child: Text(initial, style: AppTextStyles.h5Bold.withPrimaryColor()),
      );
    }
    return CommonImageView.circle(imageUrl: item.avatarUrl, size: 60);
  }
}
