import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';

/// Reusable section title with an optional "See All" action (presentation only).
class SectionHeaderWidget extends StatelessWidget {
  const SectionHeaderWidget({
    super.key,
    required this.title,
    this.actionText = 'See All',
    this.onActionTap,
  });

  final String title;
  final String actionText;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(title, style: AppTextStyles.h5Bold, maxLines: 1, overflow: TextOverflow.ellipsis)),
        GestureDetector(
          onTap: onActionTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: Text(actionText, style: AppTextStyles.bodyMediumBold.withPrimaryColor()),
          ),
        ),
      ],
    );
  }
}
