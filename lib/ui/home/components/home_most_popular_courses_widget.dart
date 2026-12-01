import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/domain/entity/course/category_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/ui/widgets/course/course_item_widget.dart';
import 'package:flutter_bloc_template/ui/widgets/custom_chip_widget.dart';
import 'package:flutter_bloc_template/ui/widgets/section_header_widget.dart';
import 'package:gap/gap.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';

class HomeMostPopularCoursesWidget extends StatelessWidget {
  const HomeMostPopularCoursesWidget(
      {super.key,
      required this.courses,
      required this.categories,
      required this.onCategoryChanged,
      required this.categoryId});

  final List<CourseEntity> courses;
  final List<CategoryEntity> categories;
  final String categoryId;

  final ValueChanged<CategoryEntity> onCategoryChanged;

  /// Daftar kursus sesuai kategori yang dipilih. Id 'all' (atau kategori yang
  /// tidak dikenal) menampilkan semua kursus.
  List<CourseEntity> get _courseList {
    final selected = categories.where((c) => c.id == categoryId);
    if (selected.isEmpty) return courses;
    final name = selected.first.name.toLowerCase();
    return courses.where((c) => c.category.toLowerCase() == name).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding:
              EdgeInsets.symmetric(horizontal: Dimens.paddingHorizontalLarge),
          child: SectionHeaderWidget(title: 'Most Popular Courses'),
        ),
        const Gap(Dimens.paddingVertical),
        _categories(),
        const Gap(Dimens.paddingVertical),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.current.scaffoldColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding:
              const EdgeInsets.symmetric(horizontal: Dimens.paddingHorizontal)
                  .copyWith(top: 20, bottom: 8),
          child: _items(context),
        ),
      ],
    );
  }

  Widget _categories() {
    if (categories.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
            horizontal: Dimens.paddingHorizontalLarge),
        separatorBuilder: (_, __) => const Gap(10),
        itemCount: categories.length,
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, index) {
          final item = categories[index];
          final bool selected = item.id == categoryId;
          return CustomChipWidget(
            label: item.name,
            selected: selected,
            onSelected: (_) {
              onCategoryChanged.call(item);
            },
          );
        },
      ),
    );
  }

  Widget _items(BuildContext context) {
    return Column(
      children: List<Widget>.generate(
        _courseList.length,
        (i) {
          final item = _courseList[i];
          return CourseItemWidget(
            item: item,
            onTap: () {
              AutoRouter.of(context).push(CourseDetailRoute(id: item.id));
            },
          );
        },
      ).toList(),
    );
  }
}
