import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/shared_view/common_image_view.dart';

/// Shows the user's photo, or their initials when there is no photo.
class UserAvatarWidget extends StatelessWidget {
  const UserAvatarWidget({super.key, required this.avatarUrl, required this.name, required this.size});

  final String avatarUrl;
  final String name;
  final double size;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    if (avatarUrl.isNotEmpty) {
      return CommonImageView.circle(imageUrl: avatarUrl, size: size);
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppColors.current.gradientBlue),
      child: Text(
        _initials,
        style: TextStyle(
          color: AppColors.current.onPrimary,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
