import 'package:flutter/widgets.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';

class CourseCategoryNameWidget extends StatelessWidget {
  const CourseCategoryNameWidget({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.current.primary100, borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      child: Text(name, style: AppTextStyles.bodyXSmallSemiBold.withPrimaryColor()),
    );
  }
}
