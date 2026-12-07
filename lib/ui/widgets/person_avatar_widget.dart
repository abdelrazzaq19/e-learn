import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Foto profil bulat (mentor / reviewer).
///
/// Kalau foto kosong, sedang dimuat, atau gagal dimuat (offline / URL rusak),
/// yang tampil adalah inisial nama di atas gradasi warna, bukan ikon error.
/// Warna gradasi konsisten untuk nama yang sama.
class PersonAvatarWidget extends StatelessWidget {
  const PersonAvatarWidget({
    super.key,
    required this.name,
    required this.avatarUrl,
    required this.size,
    this.showRing = false,
  });

  final String name;
  final String avatarUrl;
  final double size;

  /// Cincin gradasi tipis di sekeliling foto.
  final bool showRing;

  /// Ukuran total termasuk cincin.
  static double outerSize(double size, {bool showRing = false}) =>
      showRing ? size + 10 : size;

  static const _palettes = <List<Color>>[
    [Color(0xff6479F4), Color(0xff3D5AF1)],
    [Color(0xff35DEBC), Color(0xff22BB9C)],
    [Color(0xffFFAB38), Color(0xffFB9400)],
    [Color(0xffFF8A9B), Color(0xffFF4D67)],
    [Color(0xffA78BFA), Color(0xff7C3AED)],
    [Color(0xff38BDF8), Color(0xff0284C7)],
  ];

  String get _initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Widget _initialsView() {
    final seed = name.codeUnits.fold<int>(0, (p, e) => p + e);
    final colors = _palettes[seed % _palettes.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        _initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photo = ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: avatarUrl.isEmpty
            ? _initialsView()
            : CachedNetworkImage(
                imageUrl: avatarUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 200),
                placeholder: (_, __) => _initialsView(),
                errorWidget: (_, __, ___) => _initialsView(),
              ),
      ),
    );
    if (!showRing) return photo;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.current.gradientBlue,
      ),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.current.otherWhite,
        ),
        child: photo,
      ),
    );
  }
}
