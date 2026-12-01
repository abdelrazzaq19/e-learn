import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:gap/gap.dart';

import '../../resource/generated/assets.gen.dart';

class CommonCheckbox extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool?> onChanged;

  const CommonCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          value
              ? Assets.icons.checkboxChecked.svg()
              : Assets.icons.checkboxUnchecked.svg(),
          const Gap(12),
          Text(label, style: AppTextStyles.bodyMediumSemiBold),
        ],
      ),
    );
  }
}
