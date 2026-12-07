import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/domain/entity/course/promote_entity.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Banner promo di Home: carousel kartu bergradasi dengan badge, judul,
/// deskripsi, tombol ajakan, ilustrasi ikon, dan indikator titik di bawah.
///
/// Promo dari API tampil lebih dulu, diikuti slide e-learning bawaan.
class HomeBannerSlideWidget extends StatefulWidget {
  const HomeBannerSlideWidget({super.key, required this.items});

  final List<PromoteEntity> items;

  @override
  State<HomeBannerSlideWidget> createState() => _HomeBannerSlideWidgetState();
}

class _HomeBannerSlideWidgetState extends State<HomeBannerSlideWidget> {
  static const double _height = 184;
  static const double _radius = 24;
  static const double _maxWidth = 720;

  final PageController _controller = PageController();
  Timer? _timer;
  int _index = 0;

  // ---------------------------------------------------------------- slides

  static const _defaults = <_Slide>[
    _Slide(
      badge: 'Baru',
      title: 'Belajar Skill Baru',
      subtitle: 'Materi video terstruktur, siap dipelajari kapan saja.',
      cta: 'Mulai Belajar',
      icon: Icons.school_rounded,
      colors: [Color(0xff3D5AF1), Color(0xff6C84FF)],
    ),
    _Slide(
      badge: 'Populer',
      title: 'Kursus Programming',
      subtitle: 'Dari Flutter, Python, hingga Data Science.',
      cta: 'Lihat Kursus',
      icon: Icons.code_rounded,
      colors: [Color(0xff0E7A4F), Color(0xff22BB86)],
    ),
    _Slide(
      badge: 'Desain',
      title: 'Kuasai UI/UX Design',
      subtitle: 'Belajar Figma dari riset sampai prototype.',
      cta: 'Mulai Sekarang',
      icon: Icons.palette_rounded,
      colors: [Color(0xff6D2BD9), Color(0xff9B6BFF)],
    ),
    _Slide(
      badge: 'Bisnis',
      title: 'Bangun Bisnis Online',
      subtitle: 'Validasi ide hingga dapat pelanggan pertama.',
      cta: 'Pelajari',
      icon: Icons.rocket_launch_rounded,
      colors: [Color(0xffD9650B), Color(0xffFFA14A)],
    ),
    _Slide(
      badge: 'Sertifikat',
      title: 'Raih Sertifikat',
      subtitle: 'Selesaikan kursus dan dapatkan sertifikat penyelesaian.',
      cta: 'Cari Kursus',
      icon: Icons.workspace_premium_rounded,
      colors: [Color(0xff0B7C94), Color(0xff2CC4DE)],
    ),
  ];

  List<_Slide> get _slides {
    final promos = <_Slide>[];
    for (var i = 0; i < widget.items.length; i++) {
      final p = widget.items[i];
      final base = _defaults[i % _defaults.length];
      promos.add(_Slide(
        badge: p.discount.trim().isEmpty ? 'Promo' : '${p.discount} OFF',
        title: p.title.trim().isEmpty ? 'Promo Spesial' : p.title.trim(),
        subtitle: p.description.trim().isEmpty
            ? 'Jangan lewatkan penawaran terbatas ini.'
            : p.description.trim(),
        cta: 'Lihat Promo',
        icon: Icons.local_offer_rounded,
        colors: base.colors,
      ));
    }
    return [...promos, ..._defaults];
  }

  // ------------------------------------------------------------- lifecycle

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_controller.hasClients) return;
      final total = _slides.length;
      if (total < 2) return;
      _controller.animateToPage(
        (_index + 1) % total,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final slides = _slides;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: _height,
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                itemCount: slides.length,
                itemBuilder: (_, i) => _card(slides[i]),
              ),
            ),
            const Gap(12),
            _dots(slides.length),
          ],
        ),
      ),
    );
  }

  Widget _dots(int total) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == _index ? 22 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == _index
                  ? AppColors.current.primary500
                  : AppColors.current.greyscale300,
              borderRadius: BorderRadius.circular(100),
            ),
          ),
      ],
    );
  }

  // ----------------------------------------------------------------- kartu

  Widget _card(_Slide s) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: s.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: [
          BoxShadow(
            color: s.colors.first.withValues(alpha: .30),
            offset: const Offset(0, 10),
            blurRadius: 22,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: Stack(
          children: [
            // Dekorasi lingkaran halus di latar.
            Positioned(right: -36, top: -44, child: _circle(150, .10)),
            Positioned(left: -30, bottom: -60, child: _circle(130, .07)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
              child: Row(
                children: [
                  Expanded(child: _text(s)),
                  const Gap(8),
                  _art(s),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size, double alpha) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      ),
    );
  }

  Widget _text(_Slide s) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .22),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            s.badge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyXSmallBold
                .copyWith(color: Colors.white, fontSize: 11),
          ),
        ),
        const Gap(8),
        Text(
          s.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.h5Bold
              .copyWith(color: Colors.white, fontSize: 19, height: 1.15),
        ),
        const Gap(4),
        Text(
          s.subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodySmallMedium.copyWith(
              color: Colors.white.withValues(alpha: .9),
              fontSize: 12,
              height: 1.3),
        ),
        const Gap(10),
        _cta(s),
      ],
    );
  }

  Widget _cta(_Slide s) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(100),
      child: InkWell(
        borderRadius: BorderRadius.circular(100),
        onTap: () => AutoRouter.of(context).push(const HomeSearchRoute()),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.cta,
                style: AppTextStyles.bodySmallBold
                    .copyWith(color: s.colors.first, fontSize: 12),
              ),
              const Gap(4),
              Icon(Icons.arrow_forward_rounded,
                  size: 14, color: s.colors.first),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------- ilustrasi

  Widget _art(_Slide s) {
    return SizedBox(
      width: 104,
      height: 124,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _circle(104, .14),
          _circle(76, .16),
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .18),
                  offset: const Offset(0, 6),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Icon(s.icon, size: 32, color: s.colors.first),
          ),
          Positioned(
            top: 8,
            right: 2,
            child: _mini(Icons.star_rounded, const Color(0xffFFAB38)),
          ),
          Positioned(
            bottom: 12,
            left: 0,
            child: _mini(Icons.check_rounded, const Color(0xff22C55E)),
          ),
        ],
      ),
    );
  }

  Widget _mini(IconData icon, Color color) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .15),
            offset: const Offset(0, 3),
            blurRadius: 8,
          ),
        ],
      ),
      child: Icon(icon, size: 16, color: color),
    );
  }
}

// ------------------------------------------------------------------- model

class _Slide {
  const _Slide({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.icon,
    required this.colors,
  });

  final String badge;
  final String title;
  final String subtitle;
  final String cta;
  final IconData icon;
  final List<Color> colors;
}
