import 'package:flutter_bloc_template/data/local/enrollment_service.dart';
import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/helper/duration_provider.dart';
import 'package:flutter_bloc_template/base/shared_view/foundation_state.dart';
import 'package:flutter_bloc_template/base/shared_view/common_bottom_navigator_bar_background.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_image_view.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/lesson_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/review_entity.dart';
import 'package:flutter_bloc_template/domain/entity/enum/enum.dart';
import 'package:flutter_bloc_template/ui/course/page/course_detail/bloc/course_detail_bloc.dart';
import 'package:flutter_bloc_template/ui/course/page/course_detail/bloc/course_detail_event.dart';
import 'package:flutter_bloc_template/ui/course/page/course_detail/bloc/course_detail_state.dart';
import 'package:flutter_bloc_template/ui/course/page/course_detail/components/course_information_widget.dart';
import 'package:flutter_bloc_template/ui/course/page/course_detail/components/course_persistent_header_delegate.dart';
import 'package:flutter_bloc_template/ui/course/page/course_detail/components/tabs/course_about_tab_widget.dart';
import 'package:flutter_bloc_template/ui/course/page/course_detail/components/tabs/course_lessons_tab_widget.dart';
import 'package:flutter_bloc_template/ui/course/page/course_detail/components/tabs/course_reviews_tab_widget.dart';
import 'package:gap/gap.dart';

import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';

@RoutePage()
class CourseDetailPage extends StatefulWidget {
  const CourseDetailPage({super.key, @PathParam('id') required this.id});

  final String id;

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState
    extends FoundationState<CourseDetailPage, CourseDetailBloc> {
  final ScrollController _scrollController = ScrollController();

  final ValueNotifier<bool> isHeaderVisible = ValueNotifier(false);

  static const double _scrollThreshold = 300;

  @override
  void initState() {
    super.initState();
    bloc.add(FetchCourseDetailEvent(courseId: widget.id));
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    isHeaderVisible.dispose();
    super.dispose();
  }

  void _onScroll() {
    final shouldShowHeader =
        _scrollController.position.pixels >= _scrollThreshold;
    if (isHeaderVisible.value != shouldShowHeader) {
      isHeaderVisible.value = shouldShowHeader;
    }
  }

  @override
  Widget buildPage(BuildContext context) {
    return DefaultTabController(
      length: CourseTab.values.length,
      child: BlocBuilder<CourseDetailBloc, CourseDetailState>(
        buildWhen: (prev, curr) => prev.course != curr.course,
        builder: (context, state) {
          return CommonScaffold(
            body: Stack(
              children: [
                NestedScrollView(
                  controller: _scrollController,
                  headerSliverBuilder:
                      (BuildContext context, bool innerBoxIsScrolled) {
                    return [
                      ValueListenableBuilder<bool>(
                        valueListenable: isHeaderVisible,
                        builder: (_, visible, __) {
                          return SliverAppBar(
                            expandedHeight: 300,
                            pinned: true,
                            scrolledUnderElevation: 0,
                            backgroundColor: AppColors.current.otherWhite,
                            title: AnimatedCrossFade(
                                firstChild: Text(state.course.title,
                                    style: AppTextStyles.h5Bold,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                secondChild: const SizedBox.shrink(),
                                crossFadeState: !visible
                                    ? CrossFadeState.showSecond
                                    : CrossFadeState.showFirst,
                                duration: const ShortDuration()),
                            leading: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.current.otherWhite
                                      .withValues(alpha: .92),
                                ),
                                child: IconButton(
                                  onPressed: () =>
                                      AutoRouter.of(context).back(),
                                  icon: _backButton(),
                                ),
                              ),
                            ),
                            flexibleSpace: FlexibleSpaceBar(
                              background: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CommonImageView(imageUrl: state.course.image),
                                  // Gradasi di bawah gambar supaya transisi ke konten halus.
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: 0,
                                    height: 120,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            AppColors.current.otherWhite
                                                .withValues(alpha: .85),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      SliverToBoxAdapter(child: _information(state.course)),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: CoursePersistentHeaderDelegate(
                          onTap: (i) {
                            bloc.add(CourseTabChangedEvent(
                                tab: CourseTab.values[i]));
                          },
                        ),
                      )
                    ];
                  },
                  body: TabBarView(children: [
                    BlocSelector<CourseDetailBloc, CourseDetailState,
                        List<LessonEntity>>(
                      selector: (state) => state.lessons,
                      builder: (_, lessons) {
                        return CourseAboutTabWidget(
                            item: state.course, lessons: lessons);
                      },
                    ),
                    BlocSelector<CourseDetailBloc, CourseDetailState,
                        List<LessonEntity>>(
                      selector: (state) => state.lessons,
                      builder: (_, lessons) {
                        return CourseLessonsTabWidget(
                            lessons: lessons, course: state.course);
                      },
                    ),
                    BlocSelector<CourseDetailBloc, CourseDetailState,
                        List<ReviewEntity>>(
                      selector: (state) => state.reviews,
                      builder: (_, reviews) {
                        return CourseReviewsTabWidget(
                            reviews: reviews, course: state.course);
                      },
                    ),
                  ]),
                ),
              ],
            ),
            bottomNavigationBar: AnimatedBuilder(
              animation: EnrollmentService.instance,
              builder: (_, __) {
                final enrolled =
                    EnrollmentService.instance.isEnrolled(state.course.id);
                return CommonBottomNavigatorBarBackground(
                  visibleBorder: false,
                  child: Row(
                    children: [
                      if (!enrolled) ...[
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total price',
                                style: AppTextStyles.bodySmallMedium.copyWith(
                                    color: AppColors.current.greyscale600)),
                            const Gap(2),
                            Text(state.course.displayPrice(),
                                style: AppTextStyles.h5Bold.withPrimaryColor()),
                          ],
                        ),
                        const Gap(20),
                      ],
                      Expanded(
                        child: CommonButton(
                          fullWidth: true,
                          onPressed: () => _onEnrollPressed(state, enrolled),
                          title: enrolled ? 'Continue Learning' : 'Enroll Now',
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onEnrollPressed(CourseDetailState state, bool enrolled) async {
    final service = EnrollmentService.instance;
    final lessons = state.lessons;
    if (!enrolled) {
      await service.enroll(state.course, totalLessons: lessons.length);
      if (!mounted) return;
      _showMessage("You're enrolled! Find this course under My Course.");
      return;
    }
    LessonEntity? next;
    for (final lesson in lessons) {
      if (!service.isLessonDone(state.course.id, lesson.id)) {
        next = lesson;
        break;
      }
    }
    next ??= lessons.isEmpty ? null : lessons.first;
    if (next == null) {
      _showMessage('Lessons are not available yet.');
      return;
    }
    service.startLesson(state.course.id, next.id);
    AutoRouter.of(context).push(LessonVideoPlayerRoute(
      videoUrl: EnrollmentService.sampleVideoUrl,
      title: next.title,
    ));
  }

  Widget _backButton([ColorFilter? colorFilter]) {
    return Assets.icons.arrowLeft.svg(
      colorFilter: colorFilter ??
          ColorFilter.mode(AppColors.current.greyscale900, BlendMode.srcIn),
    );
  }

  Widget _information(CourseEntity item) {
    return Padding(
      padding: const EdgeInsets.all(Dimens.paddingHorizontalLarge)
          .copyWith(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CourseInformationWidget(
            item: item,
            onToggleFavorite: () {
              bloc.add(ToggleFavoriteCourseEvent());
            },
          ),
          const Gap(Dimens.paddingVerticalLarge),
          Divider(height: 1, color: AppColors.current.greyscale200),
        ],
      ),
    );
  }
}
