import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/shared_view/common_expandable_section.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:gap/gap.dart';

/// Satu pertanyaan umum yang bisa dibuka dan ditutup.
class HelpCenterItemWidget extends StatelessWidget {
  const HelpCenterItemWidget({
    super.key,
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    bool expand = false;
    return StatefulBuilder(
      builder: (_, setState) {
        return GestureDetector(
          onTap: () {
            setState(() {
              expand = !expand;
            });
          },
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.all(Dimens.paddingVerticalLarge),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: AppColors.current.otherWhite,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xff04060F).withValues(alpha: .05),
                    offset: const Offset(0, 4),
                    blurRadius: 60,
                  )
                ]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                        child: Text(question, style: AppTextStyles.h6Bold)),
                    const Gap(12),
                    AnimatedRotation(
                      turns: expand ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Assets.icons.arrowDownBold2.svg(
                          colorFilter: ColorFilter.mode(
                              AppColors.current.primary500, BlendMode.srcIn)),
                    ),
                  ],
                ),
                CommonExpandableSection(
                  expand: expand,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Gap(16),
                      Divider(height: 1, color: AppColors.current.greyscale200),
                      const Gap(16),
                      Text(
                        answer,
                        style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.current.greyscale800,
                            height: 20 / 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
