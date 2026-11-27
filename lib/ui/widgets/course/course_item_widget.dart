import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/di/di.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/domain/use_case/course/watch_favorite_course_stream_use_case.dart';
import 'package:flutter_bloc_template/ui/widgets/course/course_rating_widget.dart';
import 'package:gap/gap.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/shared_view/common_image_view.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'course_category_name_widget.dart';

class CourseItemWidget extends StatefulWidget {
  const CourseItemWidget({super.key, required this.item, this.onTap});

  final CourseEntity item;
  final VoidCallback? onTap;

  @override
  State<CourseItemWidget> createState() => _CourseItemWidgetState();
}

class _CourseItemWidgetState extends State<CourseItemWidget> {
  late bool _isFav = false;
  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription =
        SL.get<WatchFavoriteCourseStreamUseCase>().invoke().listen((data) {
      if (data.id == widget.item.id) {
        setState(() {
          _isFav = data.isFav;
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(bottom: Dimens.paddingVertical),
        decoration: BoxDecoration(
          color: AppColors.current.otherWhite,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xff0F172A).withValues(alpha: .06),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CommonImageView(
              imageUrl: widget.item.image,
              width: 112,
              height: 124,
              radius: 18,
            ),
            const Gap(14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: CourseCategoryNameWidget(name: widget.item.category)),
                      const Gap(8),
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.current.primary100,
                        ),
                        child: (_isFav ? Assets.icons.bookmarkBold : Assets.icons.bookmarkCurved).svg(
                          width: 18,
                          colorFilter: ColorFilter.mode(AppColors.current.primary500, BlendMode.srcIn),
                        ),
                      ),
                    ],
                  ),
                  const Gap(10),
                  Text(
                    widget.item.title,
                    style: AppTextStyles.bodyXLargeBold,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Gap(8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('\$${widget.item.price}', style: AppTextStyles.h6Bold.withPrimaryColor()),
                      const Gap(8),
                      Text(
                        '\$${widget.item.originalPrice}',
                        style: AppTextStyles.bodySmallMedium.copyWith(
                          color: AppColors.current.greyscale500,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                  const Gap(8),
                  CourseRatingWidget(total: widget.item.reviewsCount, rating: widget.item.rating),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
