import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/shared_view/common_image_view.dart';

/// Shows the user's photo, or their initials when there is no photo.
///
/// [avatarUrl] bisa berupa alamat internet (misalnya foto akun Google) atau
/// foto yang diunggah pengguna dalam bentuk `data:image/...;base64,...`.
class UserAvatarWidget extends StatelessWidget {
  const UserAvatarWidget(
      {super.key,
      required this.avatarUrl,
      required this.name,
      required this.size});

  final String avatarUrl;
  final String name;
  final double size;

  /// Hasil decode disimpan sebentar supaya foto tidak di-decode ulang tiap build.
  static final Map<String, Uint8List> _cache = {};

  static Uint8List? _decode(String dataUri) {
    final cached = _cache[dataUri];
    if (cached != null) return cached;
    try {
      final bytes = base64Decode(dataUri.substring(dataUri.indexOf(',') + 1));
      if (_cache.length >= 4) _cache.remove(_cache.keys.first);
      _cache[dataUri] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  String get _initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    if (avatarUrl.startsWith('data:image')) {
      final bytes = _decode(avatarUrl);
      if (bytes != null) {
        return ClipOval(
          child: Image.memory(bytes,
              width: size,
              height: size,
              fit: BoxFit.cover,
              gaplessPlayback: true),
        );
      }
    } else if (avatarUrl.isNotEmpty) {
      return CommonImageView.circle(imageUrl: avatarUrl, size: size);
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          shape: BoxShape.circle, gradient: AppColors.current.gradientBlue),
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
