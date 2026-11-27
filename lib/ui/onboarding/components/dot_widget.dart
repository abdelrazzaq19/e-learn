import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';

class DotWidget extends StatelessWidget {
  const DotWidget({
    super.key,
    required this.index,
    required this.total,
    this.selectedColor,
    this.unSelectedColor,
  });

  final int index;
  final int total;
  final Color? selectedColor;
  final Color? unSelectedColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List<Widget>.generate(
        total,
        (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          width: i == index ? 24 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: i == index
                ? (selectedColor ?? AppColors.current.primary500)
                : (unSelectedColor ?? AppColors.current.greyscale300),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ).toList(),
    );
  }
}
