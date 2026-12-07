import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/shared_view/common_expandable_text.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/lesson_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/mentor_entity.dart';
import 'package:flutter_bloc_template/ui/widgets/mentor/mentor_profile_sheet.dart';
import 'package:flutter_bloc_template/ui/widgets/person_avatar_widget.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class CourseAboutTabWidget extends StatelessWidget {
  const CourseAboutTabWidget({
    super.key,
    required this.item,
    this.lessons = const [],
  });

  final CourseEntity item;
  final List<LessonEntity> lessons;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding:
          const EdgeInsets.symmetric(horizontal: Dimens.paddingHorizontalLarge)
              .copyWith(top: Dimens.paddingVerticalLarge, bottom: 32),
      children: [
        if (item.mentor.name.isNotEmpty) ...[
          _title('Instructor'),
          const Gap(12),
          _mentorCard(context, item.mentor),
          const Gap(28),
        ],
        if (item.about.trim().isNotEmpty) ...[
          _title('About this course'),
          const Gap(12),
          CommonExpandableText(content: item.about, limitCharacters: 280),
          const Gap(16),
        ],
        _includes(),
        if (lessons.isNotEmpty) ...[
          const Gap(28),
          _title("What you'll learn"),
          const Gap(14),
          ...lessons.take(6).map(_learnRow),
        ],
        if (item.tools.isNotEmpty) ...[
          const Gap(28),
          _title('Tools'),
          const Gap(14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: item.tools
                .where((t) => t.name.isNotEmpty)
                .map((t) => _toolChip(t.name))
                .toList(),
          ),
        ],
      ],
    );
  }

  Widget _title(String text) => Text(text, style: AppTextStyles.h5Bold);

  // ---------------------------------------------------------------- mentor

  Widget _mentorCard(BuildContext context, MentorEntity mentor) {
    return Material(
      color: AppColors.current.otherWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppColors.current.greyscale200),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => MentorProfileSheet.show(context, mentor),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              PersonAvatarWidget(
                name: mentor.name,
                avatarUrl: mentor.avatarUrl,
                size: 56,
                showRing: true,
              ),
              const Gap(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(mentor.name,
                              style: AppTextStyles.bodyXLargeBold,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                        const Gap(6),
                        Icon(Icons.verified_rounded,
                            size: 18, color: AppColors.current.primary500),
                      ],
                    ),
                    const Gap(2),
                    Text(
                      mentor.title,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.current.greyscale700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Gap(8),
                    Row(
                      children: [
                        Icon(Icons.star_rounded,
                            size: 16, color: AppColors.current.warning),
                        const Gap(4),
                        Text(mentor.rating.toStringAsFixed(1),
                            style: AppTextStyles.bodySmallBold),
                        if (mentor.students > 0) ...[
                          const Gap(12),
                          Icon(Icons.people_alt_outlined,
                              size: 16, color: AppColors.current.greyscale600),
                          const Gap(4),
                          Text(
                            '${NumberFormat.compact().format(mentor.students)} students',
                            style: AppTextStyles.bodySmallMedium.copyWith(
                                color: AppColors.current.greyscale600),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const Gap(8),
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.current.greyscale500),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------- includes

  Widget _includes() {
    final rows = <(IconData, String)>[
      if (item.duration > 0)
        (Icons.play_circle_outline_rounded, '${item.duration} hours of video'),
      if (lessons.isNotEmpty)
        (Icons.menu_book_outlined, '${lessons.length} lessons'),
      if (lessons.any((l) => l.isFree))
        (Icons.lock_open_rounded, 'Free preview lesson'),
      if (item.certificate)
        (Icons.workspace_premium_outlined, 'Certificate of completion'),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title('This course includes'),
        const Gap(14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.current.otherWhite,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.current.greyscale200),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const Gap(14),
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.current.primary100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(rows[i].$1,
                          size: 20, color: AppColors.current.primary500),
                    ),
                    const Gap(14),
                    Expanded(
                        child: Text(rows[i].$2,
                            style: AppTextStyles.bodyLargeSemiBold)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- learn

  Widget _learnRow(LessonEntity lesson) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_rounded,
              size: 22, color: AppColors.current.primary500),
          const Gap(12),
          Expanded(
            child: Text(
              lesson.title,
              style: AppTextStyles.bodyLargeMedium
                  .copyWith(color: AppColors.current.greyscale800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolChip(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.current.greyscale300),
      ),
      child: Text(name, style: AppTextStyles.bodyMediumSemiBold),
    );
  }
}
