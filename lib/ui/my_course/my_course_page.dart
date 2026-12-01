import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/shared_view/common_app_bar.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_image_view.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';
import 'package:flutter_bloc_template/base/extension/svg_theme_extension.dart';
import 'package:flutter_bloc_template/data/local/course_catalog.dart';
import 'package:flutter_bloc_template/data/local/enrollment_service.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/domain/entity/enum/enum.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:flutter_bloc_template/ui/my_course/components/learning_stats_card.dart';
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
              onPressed: () =>
                  AutoRouter.of(context).push(const HomeSearchRoute()),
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
                    tabs: MyCourseTab.values
                        .map<Widget>((e) => Tab(text: e.fromTitle()))
                        .toList(),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _ongoingTab(context, service),
                      _completedTab(context, service),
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

  // ---------------------------------------------------------------------------
  // Tab OnGoing
  // ---------------------------------------------------------------------------

  Widget _ongoingTab(BuildContext context, EnrollmentService service) {
    final items = service.ongoing;
    final hero = _continueCourse(items);
    final rest = items.where((e) => e.id != hero?.id).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        if (service.all.isNotEmpty)
          const LearningStatsCard(margin: EdgeInsets.zero),
        if (hero != null) ...[
          const Gap(24),
          _sectionTitle('Continue learning'),
          const Gap(12),
          _continueCard(context, hero),
        ],
        if (rest.isNotEmpty) ...[
          const Gap(24),
          _sectionTitle('In progress', count: rest.length),
          const Gap(12),
          for (final course in rest) ...[
            _item(context, course),
            const Gap(16),
          ],
        ],
        if (items.isEmpty) ...[
          const Gap(8),
          _emptyCard(
            context,
            title: 'No courses in progress',
            message: 'Enroll in a course and it will show up here.',
          ),
        ],
        ..._recommended(context, service),
      ],
    );
  }

  /// Kursus yang paling layak dilanjutkan: progres tertinggi, atau yang
  /// terbaru kalau belum ada yang dimulai.
  EnrolledCourse? _continueCourse(List<EnrolledCourse> items) {
    if (items.isEmpty) return null;
    var best = items.first;
    for (final item in items) {
      if (item.progress > best.progress) best = item;
    }
    return best;
  }

  Widget _continueCard(BuildContext context, EnrolledCourse course) {
    final percent = (course.progress * 100).round();
    final onPrimary = AppColors.current.onPrimary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          AutoRouter.of(context).push(CourseDetailRoute(id: course.id)),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.current.primary500,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.current.primary500.withValues(alpha: .28),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.category.toUpperCase(),
                        style: AppTextStyles.bodySmallSemiBold
                            .copyWith(color: onPrimary.withValues(alpha: .8)),
                      ),
                      const Gap(6),
                      Text(
                        course.title,
                        style: AppTextStyles.h5Bold.copyWith(color: onPrimary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Gap(6),
                      Text(
                        _lessonsLabel(course),
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: onPrimary.withValues(alpha: .85)),
                      ),
                    ],
                  ),
                ),
                const Gap(14),
                CommonImageView(
                    imageUrl: course.image, width: 84, height: 84, radius: 18),
              ],
            ),
            const Gap(16),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: LinearProgressIndicator(
                      value: course.progress,
                      minHeight: 8,
                      backgroundColor: onPrimary.withValues(alpha: .25),
                      valueColor: AlwaysStoppedAnimation<Color>(onPrimary),
                    ),
                  ),
                ),
                const Gap(10),
                Text('$percent%',
                    style: AppTextStyles.bodySmallSemiBold
                        .copyWith(color: onPrimary)),
              ],
            ),
            const Gap(16),
            CommonButton(
              onPressed: () =>
                  AutoRouter.of(context).push(CourseDetailRoute(id: course.id)),
              title: course.completedCount == 0 ? 'Start learning' : 'Continue',
              size: CommonButtonSize.small,
              fullWidth: true,
              visibleShadow: false,
              backgroundColor: onPrimary,
              titleColor: AppColors.current.primary500,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tab Completed
  // ---------------------------------------------------------------------------

  Widget _completedTab(BuildContext context, EnrollmentService service) {
    final items = service.completed;
    if (items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          _emptyCard(
            context,
            title: 'Nothing completed yet',
            message: 'Finish every lesson of a course to see it here.',
          ),
          ..._recommended(context, service),
        ],
      );
    }
    return ListView.separated(
      itemCount: items.length,
      padding: const EdgeInsets.all(20),
      separatorBuilder: (_, __) => const Gap(16),
      itemBuilder: (_, index) => _item(context, items[index]),
    );
  }

  // ---------------------------------------------------------------------------
  // Rekomendasi
  // ---------------------------------------------------------------------------

  List<Widget> _recommended(BuildContext context, EnrollmentService service) {
    final enrolledCategories = service.all.map((e) => e.category).toSet();
    final pool =
        CourseCatalog.courses.where((c) => !service.isEnrolled(c.id)).toList()
          ..sort((a, b) {
            final ar = enrolledCategories.contains(a.category) ? 0 : 1;
            final br = enrolledCategories.contains(b.category) ? 0 : 1;
            if (ar != br) return ar - br;
            return b.rating.compareTo(a.rating);
          });
    final picks = pool.take(8).toList();
    if (picks.isEmpty) return const [];

    return [
      const Gap(28),
      _sectionTitle('Recommended for you'),
      const Gap(12),
      SizedBox(
        height: 252,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: picks.length,
          separatorBuilder: (_, __) => const Gap(14),
          itemBuilder: (_, i) => _recommendedCard(context, picks[i]),
        ),
      ),
    ];
  }

  Widget _recommendedCard(BuildContext context, CourseEntity course) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          AutoRouter.of(context).push(CourseDetailRoute(id: course.id)),
      child: Container(
        width: 210,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.current.otherWhite,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.current.greyscale200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommonImageView(
                imageUrl: course.image,
                width: double.infinity,
                height: 104,
                radius: 16),
            const Gap(10),
            CourseCategoryNameWidget(name: course.category),
            const Gap(8),
            Expanded(
              child: Text(
                course.title,
                style: AppTextStyles.bodyLargeBold,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Row(
              children: [
                const Icon(Icons.star_rounded,
                    size: 18, color: Color(0xffFB9400)),
                const Gap(4),
                Text(
                  course.rating.toStringAsFixed(1),
                  style: AppTextStyles.bodySmallSemiBold
                      .copyWith(color: AppColors.current.greyscale700),
                ),
                const Spacer(),
                Text(
                  course.displayPrice(),
                  style: AppTextStyles.bodyMediumBold
                      .copyWith(color: AppColors.current.primary500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Komponen bersama
  // ---------------------------------------------------------------------------

  Widget _sectionTitle(String title, {int? count}) {
    return Row(
      children: [
        Text(title, style: AppTextStyles.bodyXLargeBold),
        if (count != null) ...[
          const Gap(8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.current.primary100,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              '$count',
              style: AppTextStyles.bodySmallSemiBold
                  .copyWith(color: AppColors.current.primary500),
            ),
          ),
        ],
      ],
    );
  }

  Widget _emptyCard(BuildContext context,
      {required String title, required String message}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.current.greyscale200),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: AppColors.current.primary100),
            child: Icon(Icons.school_outlined,
                size: 36, color: AppColors.current.primary500),
          ),
          const Gap(16),
          Text(title, style: AppTextStyles.h5Bold, textAlign: TextAlign.center),
          const Gap(6),
          Text(
            message,
            style: AppTextStyles.bodyLargeRegular
                .copyWith(color: AppColors.current.greyscale600),
            textAlign: TextAlign.center,
          ),
          const Gap(20),
          CommonButton(
            onPressed: () => AutoTabsRouter.of(context).setActiveIndex(0),
            title: 'Browse courses',
            size: CommonButtonSize.small,
          ),
        ],
      ),
    );
  }

  String _lessonsLabel(EnrolledCourse course) {
    if (course.isCompleted) return 'Completed';
    if (course.totalLessons == 0) return 'Open the course to load lessons';
    return '${course.completedCount} of ${course.totalLessons} lessons done';
  }

  Widget _item(BuildContext context, EnrolledCourse course) {
    final percent = (course.progress * 100).round();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          AutoRouter.of(context).push(CourseDetailRoute(id: course.id)),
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
            CommonImageView(
                imageUrl: course.image, width: 100, height: 100, radius: 18),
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
                    _lessonsLabel(course),
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.current.greyscale600),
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
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.current.primary500),
                          ),
                        ),
                      ),
                      const Gap(8),
                      Text(
                        '$percent%',
                        style: AppTextStyles.bodySmallSemiBold
                            .copyWith(color: AppColors.current.greyscale700),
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
