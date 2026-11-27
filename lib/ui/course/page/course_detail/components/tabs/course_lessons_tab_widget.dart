import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/data/local/enrollment_service.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/lesson_entity.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/ui/widgets/course/lesson_item_widget.dart';
import 'package:gap/gap.dart';

class CourseLessonsTabWidget extends StatelessWidget {
  const CourseLessonsTabWidget({super.key, required this.lessons, required this.course});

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
          child: ListView.separated(
            itemCount: lessons.length,
            padding: const EdgeInsets.symmetric(horizontal: Dimens.paddingHorizontalLarge)
                .copyWith(top: Dimens.paddingVerticalLarge, bottom: Dimens.paddingVerticalLarge),
            separatorBuilder: (_, __) => const Gap(Dimens.paddingVerticalLarge),
            itemBuilder: (_, int index) {
              final item = lessons[index];
              return LessonItemWidget(
                item: item,
                index: index,
                unlocked: item.isFree || enrolled,
                completed: service.isLessonDone(course.id, item.id),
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
                    ..showSnackBar(const SnackBar(content: Text('Enroll in this course to unlock this lesson.')));
                },
              );
            },
          ),
        );
      },
    );
  }
}
