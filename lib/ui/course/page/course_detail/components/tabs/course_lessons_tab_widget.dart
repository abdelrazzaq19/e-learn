import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/data/local/enrollment_service.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/lesson_entity.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/ui/widgets/course/lesson_item_widget.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class CourseLessonsTabWidget extends StatelessWidget {
  const CourseLessonsTabWidget(
      {super.key, required this.lessons, required this.course});

  final List<LessonEntity> lessons;
  final CourseEntity course;

  @override
  Widget build(BuildContext context) {
    final service = EnrollmentService.instance;
    return AnimatedBuilder(
      animation: service,
      builder: (context, _) {
        final enrolled = service.isEnrolled(course.id);
        return Container(
          color: AppColors.current.scaffoldColor,
          child: lessons.isEmpty
              ? _empty()
              : ListView.builder(
                  itemCount: lessons.length + 1,
                  padding: const EdgeInsets.symmetric(
                          horizontal: Dimens.paddingHorizontalLarge)
                      .copyWith(top: Dimens.paddingVerticalLarge, bottom: 32),
                  itemBuilder: (_, int index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _summary(service, enrolled),
                      );
                    }
                    final item = lessons[index - 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LessonItemWidget(
                        item: item,
                        index: index - 1,
                        unlocked: item.isFree || enrolled,
                        completed: service.isLessonDone(course.id, item.id),
                        showPreviewBadge: !enrolled && item.isFree,
                        onTap: () {
                          service.startLesson(course.id, item.id);
                          AutoRouter.of(context).push(LessonVideoPlayerRoute(
                            videoUrl: EnrollmentService.sampleVideoUrl,
                            title: item.title,
                          ));
                        },
                        onLockedTap: () {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(const SnackBar(
                                content: Text(
                                    'Enroll in this course to unlock this lesson.')));
                        },
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _summary(EnrollmentService service, bool enrolled) {
    final totalMinutes = lessons.fold<int>(0, (p, e) => p + e.duration);
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    final durationText = hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
    final done =
        lessons.where((l) => service.isLessonDone(course.id, l.id)).length;
    final progress = lessons.isEmpty ? 0.0 : done / lessons.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.current.greyscale200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_outlined,
                  size: 20, color: AppColors.current.primary500),
              const Gap(8),
              Text('${lessons.length} lessons',
                  style: AppTextStyles.bodyLargeBold),
              const Gap(8),
              Text('•',
                  style: TextStyle(color: AppColors.current.greyscale500)),
              const Gap(8),
              Icon(Icons.schedule_rounded,
                  size: 18, color: AppColors.current.greyscale600),
              const Gap(4),
              Text(durationText,
                  style: AppTextStyles.bodyMediumSemiBold
                      .copyWith(color: AppColors.current.greyscale700)),
            ],
          ),
          if (enrolled) ...[
            const Gap(14),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.current.greyscale200,
                color: AppColors.current.primary500,
              ),
            ),
            const Gap(8),
            Text(
              '$done of ${lessons.length} completed',
              style: AppTextStyles.bodySmallMedium
                  .copyWith(color: AppColors.current.greyscale600),
            ),
          ],
        ],
      ),
    );
  }

  /// Tampilan kosong. Dibungkus scroll + minHeight supaya tetap di tengah
  /// kalau ruangnya cukup, dan tidak overflow kalau area tab pendek
  /// (misalnya layar lebar / landscape).
  Widget _empty() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.current.primary100),
                      child: Icon(Icons.video_library_outlined,
                          size: 32, color: AppColors.current.primary500),
                    ),
                    const Gap(16),
                    Text('No lessons yet', style: AppTextStyles.h6Bold),
                    const Gap(6),
                    Text(
                      'The mentor is still preparing the lessons for this course.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.current.greyscale600),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
