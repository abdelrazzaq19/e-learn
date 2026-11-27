import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/shared_view/foundation_state.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';
import 'package:flutter_bloc_template/domain/entity/course/mentor_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/promote_entity.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/ui/home/bloc/home_state.dart';
import 'package:flutter_bloc_template/ui/home/components/home_banner_slide_widget.dart';
import 'package:flutter_bloc_template/ui/home/components/home_most_popular_courses_widget.dart';
import 'package:flutter_bloc_template/ui/home/components/home_search_widget.dart';
import 'package:flutter_bloc_template/ui/home/components/home_top_mentors_widget.dart';
import 'package:gap/gap.dart';

import '../../domain/entity/course/category_entity.dart';
import 'bloc/home_bloc.dart';
import 'bloc/home_event.dart';
import 'components/home_app_bar_widget.dart';

@RoutePage()
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends FoundationState<HomePage, HomeBloc> {
  @override
  void initState() {
    super.initState();
    bloc.add(HomeDataRequestedEvent());
  }

  @override
  Widget buildPage(BuildContext context) {
    return CommonScaffold(
      appBar: const HomeAppBarWidget(),
      body: RefreshIndicator(
        color: AppColors.current.primary500,
        backgroundColor: AppColors.current.otherWhite,
        onRefresh: () async {
          bloc.add(HomeDataRequestedEvent());
          await Future<void>.delayed(const Duration(milliseconds: 900));
        },
        child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: Dimens.paddingHorizontalLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Gap(24),
                    GestureDetector(
                      onTap: () {
                        AutoRouter.of(context).push(const HomeSearchRoute());
                      },
                      behavior: HitTestBehavior.opaque,
                      child: IgnorePointer(
                          ignoring: true,
                          child: HomeSearchWidget(
                            onChanged: (String value) {},
                          )),
                    ),
                    const Gap(24),
                    BlocSelector<HomeBloc, HomeState, List<PromoteEntity>>(
                      selector: (state) => state.promotes,
                      builder: (_, promotes) {
                        return HomeBannerSlideWidget(items: promotes);
                      },
                    ),
                    const Gap(24),
                    BlocSelector<HomeBloc, HomeState, List<MentorEntity>>(
                      selector: (state) => state.mentors,
                      builder: (_, mentors) {
                        return HomeTopMentorsWidget(items: mentors);
                      },
                    ),
                  ],
                )),
            const Gap(24),
            BlocBuilder<HomeBloc, HomeState>(
              buildWhen: (prev, curr) =>
                  (prev.courses != curr.courses) ||
                  (prev.categories != curr.categories) ||
                  (prev.categoryId != curr.categoryId),
              builder: (_, state) {
                return HomeMostPopularCoursesWidget(
                  courses: state.courses,
                  categories: state.categories,
                  categoryId: state.categoryId,
                  onCategoryChanged: (CategoryEntity value) {
                    bloc.add(HomeCategoryChangedEvent(value.id));
                  },
                );
              },
            ),
          ],
        ),
        ),
      ),
    );
  }
}
