import 'package:flutter/widgets.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/extension/num_extension.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:flutter_bloc_template/ui/widgets/course/course_category_name_widget.dart';
import 'package:flutter_bloc_template/ui/widgets/course/course_rating_widget.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show Icons;

class CourseInformationWidget extends StatelessWidget {
  const CourseInformationWidget(
      {super.key, required this.item, required this.onToggleFavorite});

  final CourseEntity item;
  final VoidCallback onToggleFavorite;

  int get _discountPercent {
    if (item.originalPrice <= item.price || item.originalPrice == 0) return 0;
    return (((item.originalPrice - item.price) / item.originalPrice) * 100)
        .round();
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: Text(
              item.title,
              style: AppTextStyles.h4Bold,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            )),
            const Gap(12),
            GestureDetector(
              onTap: onToggleFavorite,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.current.primary100,
                ),
                child: Assets.icons.bookmarkCurved.svg(
                    width: 22,
                    colorFilter: ColorFilter.mode(
                      AppColors.current.primary500,
                      BlendMode.srcIn,
                    )),
              ),
            ),
          ],
        ),
        const Gap(14),
        Row(
          children: [
            CourseCategoryNameWidget(name: item.category),
            const Gap(Dimens.paddingHorizontal),
            Flexible(
              child: CourseRatingWidget(
                total: item.reviewsCount,
                rating: item.rating,
                textStyle: AppTextStyles.bodyMediumSemiBold,
                iconSize: 18,
              ),
            ),
          ],
        ),
        if (stats.isNotEmpty) ...[
          const Gap(20),
          _statsCard(stats),
        ],
        const Gap(20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(item.displayPrice(),
                style: AppTextStyles.h4Bold.withPrimaryColor()),
            if (_discountPercent > 0) ...[
              const Gap(10),
              Text(
                item.originalPrice.toDouble().convertToUSD(),
                style: AppTextStyles.bodyXLargeMedium.copyWith(
                  color: AppColors.current.greyscale500,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const Gap(10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.current.success.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$_discountPercent% OFF',
                  style: AppTextStyles.bodyXSmallBold
                      .copyWith(color: AppColors.current.success),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  List<(IconData, String, String)> _stats() => [
        if (item.students > 0)
          (
            Icons.people_alt_outlined,
            NumberFormat.compact().format(item.students),
            'Students'
          ),
        if (item.duration > 0)
          (Icons.schedule_rounded, '${item.duration} hrs', 'Duration'),
        if (item.certificate)
          (Icons.workspace_premium_outlined, 'Yes', 'Certificate'),
      ];

  Widget _statsCard(List<(IconData, String, String)> stats) {
    final children = <Widget>[];
    for (var i = 0; i < stats.length; i++) {
      if (i > 0) {
        children.add(Container(
            width: 1, height: 36, color: AppColors.current.greyscale300));
      }
      final s = stats[i];
      children.add(Expanded(
        child: Column(
          children: [
            Icon(s.$1, size: 22, color: AppColors.current.primary500),
            const Gap(6),
            Text(s.$2, style: AppTextStyles.bodyLargeBold),
            const Gap(2),
            Text(s.$3,
                style: AppTextStyles.bodySmallMedium
                    .copyWith(color: AppColors.current.greyscale600)),
          ],
        ),
      ));
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.current.greyscale200),
      ),
      child: Row(children: children),
    );
  }
}
