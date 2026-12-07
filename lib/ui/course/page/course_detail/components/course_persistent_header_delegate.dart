import 'package:material_ui/material_ui.dart';

import '../../../../../base/constants/ui/app_colors.dart';
import '../../../../../base/constants/ui/app_text_styles.dart';
import '../../../../../base/constants/ui/dimens.dart';
import '../../../../../domain/entity/enum/enum.dart';

/// Tab About / Lessons / Reviews dengan gaya segmented (pill).
class CoursePersistentHeaderDelegate extends SliverPersistentHeaderDelegate {
  final ValueChanged<int> onTap;

  CoursePersistentHeaderDelegate({required this.onTap});

  @override
  double get minExtent => 68;
  @override
  double get maxExtent => 68;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.current.otherWhite,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(
          horizontal: Dimens.paddingHorizontalLarge, vertical: 10),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.current.greyscale100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: TabBar(
          onTap: onTap,
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorPadding: const EdgeInsets.all(4),
          splashBorderRadius: BorderRadius.circular(14),
          labelColor: AppColors.current.onPrimary,
          unselectedLabelColor: AppColors.current.greyscale700,
          labelStyle: AppTextStyles.bodyMediumBold,
          unselectedLabelStyle: AppTextStyles.bodyMediumSemiBold,
          indicator: BoxDecoration(
            color: AppColors.current.primary500,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                offset: const Offset(0, 4),
                blurRadius: 10,
                color: AppColors.current.primary500.withValues(alpha: .3),
              ),
            ],
          ),
          tabs: CourseTab.values
              .map<Widget>((tab) => Tab(text: tab.fromTitle()))
              .toList(),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(CoursePersistentHeaderDelegate oldDelegate) {
    return true;
  }
}
