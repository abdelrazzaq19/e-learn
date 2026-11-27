import 'package:material_ui/material_ui.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';

class CustomChipWidget extends StatelessWidget {
  const CustomChipWidget({super.key, required this.label, this.selected = false, this.onSelected});

  final dynamic label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      onSelected: onSelected,
      label: label is Widget ? label : Text(label),
      labelStyle: AppTextStyles.bodyMediumSemiBold.copyWith(
        color: selected ? AppColors.current.onPrimary : AppColors.current.greyscale700,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      selected: selected,
      showCheckmark: false,
      elevation: 0,
      pressElevation: 0,
      selectedColor: AppColors.current.primary500,
      color: WidgetStateProperty.all(selected ? AppColors.current.primary500 : AppColors.current.otherWhite),
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: selected ? AppColors.current.primary500 : AppColors.current.greyscale300,
          width: 1.4,
        ),
        borderRadius: BorderRadius.circular(100),
      ),
    );
  }
}
