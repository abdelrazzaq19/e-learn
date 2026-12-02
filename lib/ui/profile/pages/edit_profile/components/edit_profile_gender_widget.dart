import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/domain/entity/enum/enum.dart';

/// Daftar pilihan gender. Memanggil [onSelected] saat salah satu diketuk.
class EditProfileGenderWidget extends StatelessWidget {
  const EditProfileGenderWidget({super.key, this.selected, this.onSelected});

  final Gender? selected;
  final ValueChanged<Gender>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: Gender.values.map<Widget>((e) {
        final isSelected = e == selected;
        return ListTile(
          onTap: () => onSelected?.call(e),
          leading: Icon(
            isSelected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded,
            color: isSelected
                ? AppColors.current.primary500
                : AppColors.current.greyscale500,
          ),
          title: Text(e.fromTitle()),
        );
      }).toList(),
    );
  }
}
