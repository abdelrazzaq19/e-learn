import 'package:material_ui/material_ui.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/shared_view/common_text_field.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';

class HomeSearchWidget extends StatelessWidget {
  const HomeSearchWidget({
    super.key,
    required this.onChanged,
    this.autoFocus = false,
    this.controller,
    this.onFilterPressed,
  });

  final ValueChanged<String> onChanged;
  final bool autoFocus;
  final TextEditingController? controller;
  final VoidCallback? onFilterPressed;

  @override
  Widget build(BuildContext context) {
    return CommonTextField(
      onChanged: onChanged,
      autoFocus: autoFocus,
      prefixIconPath: Assets.icons.searchLight.path,
      hintText: 'Search courses, mentors...',
      controller: controller,
      suffixIcon: IconButton(
        onPressed: () {
          onFilterPressed?.call();
        },
        icon: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.current.primary500,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Assets.icons.filterLight.svg(
            width: 18,
            height: 18,
            colorFilter: ColorFilter.mode(AppColors.current.onPrimary, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}
