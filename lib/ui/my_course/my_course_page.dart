import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/shared_view/common_app_bar.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_image_view.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';
import 'package:flutter_bloc_template/base/extension/svg_theme_extension.dart';
import 'package:flutter_bloc_template/data/local/enrollment_service.dart';
import 'package:flutter_bloc_template/domain/entity/enum/enum.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:flutter_bloc_template/ui/widgets/course/course_category_name_widget.dart';
import 'package:gap/gap.dart';

@RoutePage()
class MyCoursePage extends StatefulWidget {
  const MyCoursePage({super.key});

  @override
  State<MyCoursePage> createState() => _MyCoursePageState();
}

class _MyCoursePageState extends State<MyCoursePage> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: MyCourseTab.values.length,
      child: CommonScaffold(
        backgroundColor: AppColors.current.scaffoldColor,
        appBar: CommonAppBar(
          text: 'My Course',
          automaticallyImplyLeading: false,
          leadingWidth: 0,
          leadingIcon: LeadingIcon.none,
          centerTitle: false,
          actions: [
            IconButton(
              onPressed: () => AutoRouter.of(context).push(const HomeSearchRoute()),
              icon: Assets.icons.searchLight.themed(width: 26, height: 26),
            ),
            const Gap(8),
          ],
        ),
        body: AnimatedBuilder(
          animation: EnrollmentService.instance,
          builder: (context, _) {
            final service = EnrollmentService.instance;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  color: AppColors.current.otherWhite,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: TabBar(
                    tabs: MyCourseTab.values.map<Widget>((e) => Tab(text: e.fromTitle())).toList(),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _list(
                        context,
                        service.ongoing,
                        emptyTitle: 'No courses in progress',
                        emptyMessage: 'Enroll in a course and it will show up here.',
                        showBrowse: true,
                      ),
                      _list(
                        context,
                        service.completed,
                        emptyTitle: 'Nothing completed yet',
                        emptyMessage: 'Finish every lesson of a course to see it here.',
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    List<EnrolledCourse> items, {
    required String emptyTitle,
    required String emptyMessage,
    bool showBrowse = false,
  }) {
    if (items.isEmpty) {
      return _empty(context, emptyTitle, emptyMessage, showBrowse);
    }
    return ListView.separated(
      itemCount: items.length,
      padding: const EdgeInsets.all(20),
      separatorBuilder: (_, __) => const Gap(16),
      itemBuilder: (_, index) => _item(context, items[index]),
    );
  }

  Widget _empty(BuildContext context, String title, String message, bool showBrowse) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.current.primary100),
              child: Icon(Icons.school_outlined, size: 40, color: AppColors.current.primary500),
            ),
            const Gap(20),
            Text(title, style: AppTextStyles.h5Bold, textAlign: TextAlign.center),
            const Gap(8),
            Text(
              message,
              style: AppTextStyles.bodyLargeRegular.copyWith(color: AppColors.current.greyscale600),
              textAlign: TextAlign.center,
            ),
            if (showBrowse) ...[
              const Gap(24),
              CommonButton(
                onPressed: () => AutoTabsRouter.of(context).setActiveIndex(0),
                title: 'Browse courses',
                size: CommonButtonSize.small,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, EnrolledCourse course) {
    final percent = (course.progress * 100).round();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => AutoRouter.of(context).push(CourseDetailRoute(id: course.id)),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.current.otherWhite,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xff0F172A).withValues(alpha: .05),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            CommonImageView(imageUrl: course.image, width: 100, height: 100, radius: 18),
            const Gap(16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CourseCategoryNameWidget(name: course.category),
                  const Gap(8),
                  Text(
                    course.title,
                    style: AppTextStyles.bodyXLargeBold,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Gap(4),
                  Text(
                    course.isCompleted
                        ? 'Completed'
                        : '${course.completedCount} of ${course.totalLessons} lessons done',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.current.greyscale600),
                  ),
                  const Gap(10),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: LinearProgressIndicator(
                            value: course.progress,
                            minHeight: 8,
                            backgroundColor: AppColors.current.greyscale200,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.current.primary500),
                          ),
                        ),
                      ),
                      const Gap(8),
                      Text(
                        '$percent%',
                        style: AppTextStyles.bodySmallSemiBold.copyWith(color: AppColors.current.greyscale700),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
