import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/data/local/course_catalog.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/promote_entity.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Banner promo Home: carousel kartu bergradasi selebar layar dengan badge,
/// judul besar, deskripsi, tombol ajakan, ilustrasi kartu video kursus, chip
/// rating, dan indikator titik di bawah.
///
/// Tinggi banner mengikuti lebar layar, dan seluruh isinya ikut membesar
/// secara proporsional. Promo dari API tampil lebih dulu, diikuti slide
/// e-learning bawaan. Rating dan jumlah kursus di chip dihitung dari katalog.
class HomeBannerSlideWidget extends StatefulWidget {
  const HomeBannerSlideWidget({super.key, required this.items});

  final List<PromoteEntity> items;

  @override
  State<HomeBannerSlideWidget> createState() => _HomeBannerSlideWidgetState();
}

class _HomeBannerSlideWidgetState extends State<HomeBannerSlideWidget> {
  /// Tinggi desain. Isi kartu digambar pada tinggi ini lalu diskalakan ke
  /// tinggi sebenarnya.
  static const double _baseH = 208;
  static const double _radius = 28;

  // Ukuran kanvas ilustrasi.
  static const double _artW = 168;
  static const double _artH = 176;

  final PageController _controller = PageController();
  late final List<CourseEntity> _catalog;
  Timer? _timer;
  int _index = 0;

  // ---------------------------------------------------------------- slides

  static const _defaults = <_Slide>[
    _Slide(
      category: 'Programming',
      badge: 'Populer',
      title: 'Kuasai Coding dari Nol',
      subtitle: 'Flutter, Python, hingga web modern.',
      cta: 'Mulai Belajar',
      icon: Icons.code_rounded,
      colors: [Color(0xff1E2A78), Color(0xff3D5AF1), Color(0xff7C93FF)],
    ),
    _Slide(
      category: 'Design',
      badge: 'Kreatif',
      title: 'Jago UI/UX Design',
      subtitle: 'Belajar Figma dari riset sampai prototype.',
      cta: 'Lihat Kursus',
      icon: Icons.palette_rounded,
      colors: [Color(0xff4A1D96), Color(0xff7C3AED), Color(0xffB794FF)],
    ),
    _Slide(
      category: 'Business',
      badge: 'Bisnis',
      title: 'Bangun Bisnis Online',
      subtitle: 'Validasi ide hingga pelanggan pertama.',
      cta: 'Pelajari',
      icon: Icons.rocket_launch_rounded,
      colors: [Color(0xffB4500A), Color(0xffF28A1B), Color(0xffFFC27A)],
    ),
    _Slide(
      category: 'Data Science',
      badge: 'Data',
      title: 'Olah Data Jadi Insight',
      subtitle: 'Python, SQL, dan machine learning dasar.',
      cta: 'Mulai Sekarang',
      icon: Icons.insights_rounded,
      colors: [Color(0xff0B5D6B), Color(0xff17A2B8), Color(0xff7EE0F0)],
    ),
    _Slide(
      category: 'Marketing',
      badge: 'Marketing',
      title: 'Tumbuhkan Brand-mu',
      subtitle: 'SEO, media sosial, dan copywriting.',
      cta: 'Cari Kursus',
      icon: Icons.campaign_rounded,
      colors: [Color(0xff9F1239), Color(0xffE0456F), Color(0xffFF9DB5)],
    ),
    _Slide(
      category: null,
      badge: 'Sertifikat',
      title: 'Raih Sertifikat Belajar',
      subtitle: 'Selesaikan kursus, dapatkan sertifikat.',
      cta: 'Jelajahi',
      icon: Icons.workspace_premium_rounded,
      colors: [Color(0xff0A4D33), Color(0xff1BA566), Color(0xff7CE3B0)],
    ),
  ];

  List<_Slide> get _slides {
    final promos = <_Slide>[];
    for (var i = 0; i < widget.items.length; i++) {
      final p = widget.items[i];
      final base = _defaults[i % _defaults.length];
      promos.add(_Slide(
        category: null,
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

  /// (jumlah kursus, rata-rata rating) untuk kategori; null = semua kursus.
  (int, double) _statsFor(String? category) {
    final list = category == null
        ? _catalog
        : _catalog.where((c) => c.category == category).toList();
    if (list.isEmpty) return (0, 4.8);
    final avg = list.fold<double>(0, (p, c) => p + c.rating) / list.length;
    return (list.length, avg);
  }

  // ------------------------------------------------------------- lifecycle

  @override
  void initState() {
    super.initState();
    _catalog = CourseCatalog.courses;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_controller.hasClients) return;
      final total = _slides.length;
      if (total < 2) return;
      _controller.animateToPage(
        (_index + 1) % total,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Posisi geser relatif terhadap halaman [i] (0 = tepat di tengah).
  double _delta(int i) {
    if (!_controller.hasClients || !_controller.position.hasPixels) {
      return (_index - i).toDouble();
    }
    return (_controller.page ?? _index.toDouble()) - i;
  }

  /// Tinggi banner: ~216 di HP, naik mengikuti lebar sampai 340 di layar lebar.
  double _heightFor(double width) {
    if (width < 480) return 216;
    return (width * .30).clamp(240.0, 340.0);
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final slides = _slides;
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth.isFinite
            ? c.maxWidth
            : MediaQuery.of(context).size.width;
        final h = _heightFor(w);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: w,
              height: h,
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                itemCount: slides.length,
                itemBuilder: (_, i) => AnimatedBuilder(
                  animation: _controller,
                  builder: (_, __) => _card(slides[i], _delta(i), w, h),
                ),
              ),
            ),
            const Gap(14),
            _dots(slides.length),
          ],
        );
      },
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
            width: i == _index ? 24 : 7,
            height: 7,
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

  Widget _card(_Slide s, double delta, double w, double h) {
    final (count, avg) = _statsFor(s.category);
    final k = h / _baseH; // faktor skala isi kartu
    final dw = w / k; // lebar desain
    final compact = dw < 420;
    final artWidth = compact ? 118.0 : _artW;
    final artHeight = compact ? _artH * (118 / _artW) : _artH;

    return Container(
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: Colors.white.withValues(alpha: .16)),
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: s.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0, .55, 1],
        ),
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: Stack(
          children: [
            // Latar: gelombang, kilau, dan cahaya (ukuran sebenarnya).
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _WavePainter()),
              ),
            ),
            Positioned(
              left: w * .36,
              top: -h * .3,
              child: IgnorePointer(
                child: Transform.rotate(
                  angle: .5,
                  child: Container(
                    width: h * .34,
                    height: h * 1.7,
                    color: Colors.white.withValues(alpha: .05),
                  ),
                ),
              ),
            ),
            Positioned(
                right: -h * .2, top: -h * .26, child: _glow(h * .85, .22)),
            Positioned(
                left: -h * .24, bottom: -h * .36, child: _glow(h * .75, .12)),
            // Isi kartu: digambar pada tinggi desain lalu diskalakan.
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.fitHeight,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: dw,
                  height: _baseH,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                        compact ? 22 : 30, 18, compact ? 6 : 24, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (_, tc) => FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: tc.maxWidth,
                                child: _text(s, compact),
                              ),
                            ),
                          ),
                        ),
                        const Gap(6),
                        Transform.translate(
                          offset: Offset(delta * -36, 0),
                          child: SizedBox(
                            width: artWidth,
                            height: artHeight,
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: SizedBox(
                                width: _artW,
                                height: _artH,
                                child: _art(s, count, avg),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glow(double size, double alpha) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              Colors.white.withValues(alpha: alpha),
              Colors.white.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ teks

  Widget _text(_Slide s, bool compact) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(9, 4, 12, 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .20),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: Colors.white.withValues(alpha: .28)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_awesome_rounded,
                  size: 13, color: Colors.white),
              const Gap(5),
              Flexible(
                child: Text(
                  s.badge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyXSmallBold
                      .copyWith(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        const Gap(10),
        Text(
          s.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.h4Bold.copyWith(
            color: Colors.white,
            fontSize: compact ? 21 : 26,
            fontWeight: FontWeight.w800,
            height: 1.12,
          ),
        ),
        const Gap(6),
        Text(
          s.subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodySmallMedium.copyWith(
            color: Colors.white.withValues(alpha: .92),
            fontSize: compact ? 12.5 : 14,
            height: 1.3,
          ),
        ),
        const Gap(14),
        _cta(s),
      ],
    );
  }

  Widget _cta(_Slide s) {
    final color = s.colors[1];
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(100),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(100),
        onTap: () => AutoRouter.of(context).push(const HomeSearchRoute()),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.cta,
                style: AppTextStyles.bodySmallBold.copyWith(
                  color: Color.lerp(color, Colors.black, .2),
                  fontSize: 13.5,
                ),
              ),
              const Gap(10),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                child: const Icon(Icons.arrow_forward_rounded,
                    size: 16, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------- ilustrasi

  Widget _art(_Slide s, int count, double avg) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Cincin & cahaya di belakang kartu.
        Positioned(left: 12, top: 18, child: _glow(148, .34)),
        Positioned(
          left: 24,
          top: 30,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .28)),
            ),
          ),
        ),
        // Titik-titik dekoratif.
        Positioned(
          right: 0,
          top: 8,
          child: CustomPaint(
            size: const Size(44, 44),
            painter: _DotsPainter(Colors.white.withValues(alpha: .5)),
          ),
        ),
        // Kartu bayangan di belakang (efek bertumpuk).
        Positioned(
          left: 34,
          top: 56,
          child: Transform.rotate(
            angle: .12,
            child: Container(
              width: 118,
              height: 96,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .30),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: .35)),
              ),
            ),
          ),
        ),
        // Kartu video kursus.
        Positioned(
          left: 20,
          top: 42,
          child: Transform.rotate(angle: -.09, child: _videoCard(s)),
        ),
        // Chip rating.
        Positioned(
          right: -2,
          top: 22,
          child: _chip(
            Icons.star_rounded,
            avg.toStringAsFixed(1),
            const Color(0xffFFAB38),
          ),
        ),
        // Chip jumlah kursus.
        Positioned(
          left: -6,
          bottom: 14,
          child: _chip(
            Icons.menu_book_rounded,
            count > 0 ? '$count kursus' : 'Kursus',
            s.colors[1],
          ),
        ),
      ],
    );
  }

  Widget _videoCard(_Slide s) {
    const line = Color(0xffE3E7F3);
    return Container(
      width: 124,
      height: 98,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .22),
            offset: const Offset(0, 10),
            blurRadius: 18,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail video.
          Container(
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: LinearGradient(
                colors: [s.colors[1], s.colors[0]],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 8,
                  top: 6,
                  child: Icon(s.icon,
                      size: 34, color: Colors.white.withValues(alpha: .9)),
                ),
                Positioned(
                  right: 7,
                  bottom: 6,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: Icon(Icons.play_arrow_rounded,
                        size: 18, color: s.colors[1]),
                  ),
                ),
              ],
            ),
          ),
          const Gap(8),
          Container(
            width: 84,
            height: 6,
            decoration: BoxDecoration(
                color: line, borderRadius: BorderRadius.circular(4)),
          ),
          const Gap(5),
          Container(
            width: 54,
            height: 6,
            decoration: BoxDecoration(
                color: line, borderRadius: BorderRadius.circular(4)),
          ),
          const Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: .62,
              minHeight: 4,
              backgroundColor: line,
              color: s.colors[1],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String text, Color iconColor) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 11, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .18),
            offset: const Offset(0, 5),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const Gap(5),
          Text(
            text,
            style: AppTextStyles.bodyXSmallBold
                .copyWith(color: const Color(0xff1B2340), fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- model

class _Slide {
  const _Slide({
    required this.category,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.icon,
    required this.colors,
  });

  /// Kategori katalog untuk statistik chip; null = semua kursus.
  final String? category;
  final String badge;
  final String title;
  final String subtitle;
  final String cta;
  final IconData icon;

  /// [gelap, utama, terang].
  final List<Color> colors;
}

// ----------------------------------------------------------------- painter

/// Gelombang lembut di bagian bawah kartu.
class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final back = Path()
      ..moveTo(0, h * .70)
      ..quadraticBezierTo(w * .25, h * .52, w * .5, h * .68)
      ..quadraticBezierTo(w * .78, h * .86, w, h * .62)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(back, Paint()..color = Colors.white.withValues(alpha: .07));

    final front = Path()
      ..moveTo(0, h * .84)
      ..quadraticBezierTo(w * .3, h * .70, w * .56, h * .84)
      ..quadraticBezierTo(w * .82, h * .98, w, h * .80)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
        front, Paint()..color = Colors.black.withValues(alpha: .08));
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) => false;
}

/// Grid titik dekoratif.
class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (double x = 2; x < size.width; x += 10) {
      for (double y = 2; y < size.height; y += 10) {
        canvas.drawCircle(Offset(x, y), 1.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotsPainter old) => old.color != color;
}
