import 'package:flutter_bloc_template/base/extension/svg_theme_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/domain/entity/course/lesson_entity.dart';
import 'package:gap/gap.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';

class LessonItemWidget extends StatelessWidget {
  const LessonItemWidget({
    super.key,
    required this.item,
    required this.index,
    this.onTap,
    this.onLockedTap,
    this.unlocked,
    this.completed = false,
    this.showPreviewBadge = false,
  });

  final LessonEntity item;
  final int index;
  final VoidCallback? onTap;
  final VoidCallback? onLockedTap;
  final bool? unlocked;
  final bool completed;

  /// Tampilkan label "Free preview" untuk pelajaran gratis sebelum enroll.
  final bool showPreviewBadge;

  @override
  Widget build(BuildContext context) {
    final bool unlocked = this.unlocked ?? item.isFree;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!unlocked) {
          onLockedTap?.call();
          return;
        }
        onTap?.call();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: Dimens.paddingVertical, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.current.otherWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.current.greyscale200),
          boxShadow: [
            BoxShadow(
                offset: const Offset(0, 6),
                blurRadius: 18,
                color: const Color(0xff0F172A).withValues(alpha: .04))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: unlocked
                    ? AppColors.current.primary100
                    : AppColors.current.greyscale100,
              ),
              child: Text(
                _getIndex(),
                style: AppTextStyles.bodyLargeBold.copyWith(
                  color: unlocked
                      ? AppColors.current.primary500
                      : AppColors.current.greyscale500,
                ),
              ),
            ),
            const Gap(Dimens.paddingHorizontal),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      style: AppTextStyles.bodyXLargeBold,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const Gap(6),
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded,
                          size: 14, color: AppColors.current.greyscale600),
                      const Gap(4),
                      Text('${item.duration} mins',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.current.greyscale600)),
                      if (showPreviewBadge) ...[
                        const Gap(10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.current.success
                                .withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('Free preview',
                              style: AppTextStyles.bodyXSmallBold
                                  .copyWith(color: AppColors.current.success)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const Gap(Dimens.paddingHorizontal),
            unlocked
                ? (completed
                    ? Icon(Icons.check_circle,
                        size: 32, color: AppColors.current.success)
                    : Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.current.primary500),
                        child: Assets.icons.playBold.svg(
                          width: 16,
                          height: 16,
                          colorFilter: ColorFilter.mode(
                              AppColors.current.onPrimary, BlendMode.srcIn),
                        ),
                      ))
                : Assets.icons.lockCurved.themed(
                    width: 24,
                    height: 24,
                    color: AppColors.current.greyscale500),
          ],
        ),
      ),
    );
  }

  String _getIndex() => (index + 1).toString().padLeft(2, '0');
}
