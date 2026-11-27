import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/domain/entity/course/promote_entity.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:flutter_bloc_template/ui/onboarding/components/dot_widget.dart';
import 'package:gap/gap.dart';

class HomeBannerSlideWidget extends StatefulWidget {
  const HomeBannerSlideWidget({super.key, required this.items});

  final List<PromoteEntity> items;

  @override
  State<HomeBannerSlideWidget> createState() => _HomeBannerSlideWidgetState();
}

class _HomeBannerSlideWidgetState extends State<HomeBannerSlideWidget> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.current.gradientBlue,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.current.primary500.withValues(alpha: .28),
            offset: const Offset(0, 12),
            blurRadius: 24,
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(child: IgnorePointer(ignoring: true, child: Assets.icons.vector1.svg())),
            Positioned(bottom: 0, right: 0, child: IgnorePointer(ignoring: true, child: Assets.icons.vector2.svg())),
            PageView.builder(
              onPageChanged: (i) {
                setState(() {
                  index = i;
                });
              },
              scrollDirection: Axis.horizontal,
              itemCount: widget.items.length,
              itemBuilder: (BuildContext context, int index) {
                return _item(widget.items[index]);
              },
            ),
            if (widget.items.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 14,
                child: Align(
                  alignment: Alignment.center,
                  child: DotWidget(
                    index: index,
                    total: widget.items.length,
                    selectedColor: AppColors.current.onPrimary,
                    unSelectedColor: AppColors.current.onPrimary.withValues(alpha: .4),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _item(PromoteEntity item) {
    final white = AppColors.current.onPrimary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 38),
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
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: white.withValues(alpha: .2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('${item.discount} OFF', style: AppTextStyles.bodySmallBold.copyWith(color: white)),
                    ),
                    const Gap(10),
                    Text(
                      item.title,
                      style: AppTextStyles.h5Bold.copyWith(color: white),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Gap(12),
              Text(item.discount, style: AppTextStyles.h2Bold.copyWith(color: white)),
            ],
          ),
          const Gap(10),
          Text(
            item.description,
            style: AppTextStyles.bodyMedium.copyWith(color: white.withValues(alpha: .9)),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          )
        ],
      ),
    );
  }
}
