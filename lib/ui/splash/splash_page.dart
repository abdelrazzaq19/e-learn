// lib/ui/splash/splash_page.dart

import 'dart:math' as math;

import 'package:auto_route/annotations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';

@RoutePage()
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  /// Animasi masuk (logo muncul dengan efek membal).
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// Animasi berulang (blob melayang, cincin berputar, titik memantul).
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  late final Animation<double> _logoScale = CurvedAnimation(
    parent: _intro,
    curve: Curves.easeOutBack,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _intro,
    curve: Curves.easeOut,
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    // Hormati pengaturan aksesibilitas "kurangi animasi".
    if (MediaQuery.of(context).disableAnimations) {
      _intro.value = 1;
    } else {
      _intro.forward();
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      backgroundColor: const Color(0xFF5142F5),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Gradasi pelangi: biru -> ungu -> magenta -> koral -> oranye.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1FA2FF),
                  Color(0xFF4F46F5),
                  Color(0xFF9B30F0),
                  Color(0xFFF0449F),
                  Color(0xFFFF8A3D),
                ],
                stops: [0.0, 0.28, 0.55, 0.8, 1.0],
              ),
            ),
          ),

          // Blob warna-warni yang melayang pelan.
          AnimatedBuilder(
            animation: _loop,
            builder: (context, _) {
              final t = _loop.value;
              return Stack(
                fit: StackFit.expand,
                children: [
                  _FloatingBlob(
                    t: t,
                    phase: 0.0,
                    top: -90,
                    left: -90,
                    size: 300,
                    color: const Color(0x6622D3EE), // cyan
                  ),
                  _FloatingBlob(
                    t: t,
                    phase: 0.25,
                    top: 90,
                    right: -70,
                    size: 190,
                    color: const Color(0x55FDE047), // kuning
                  ),
                  _FloatingBlob(
                    t: t,
                    phase: 0.5,
                    top: -50,
                    right: -60,
                    size: 220,
                    color: const Color(0x555EEAD4), // mint
                  ),
                  _FloatingBlob(
                    t: t,
                    phase: 0.7,
                    bottom: 120,
                    left: -80,
                    size: 200,
                    color: const Color(0x55F472B6), // pink
                  ),
                  _FloatingBlob(
                    t: t,
                    phase: 0.15,
                    bottom: -110,
                    left: -90,
                    size: 340,
                    color: const Color(0x55A855F7), // ungu
                  ),
                  _FloatingBlob(
                    t: t,
                    phase: 0.85,
                    bottom: -70,
                    right: -90,
                    size: 300,
                    color: const Color(0x66FBBF24), // amber
                  ),
                ],
              );
            },
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 40,
                ),
                child: FadeTransition(
                  opacity: _fade,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScaleTransition(
                        scale: _logoScale,
                        child: _buildLogo(),
                      ),
                      const SizedBox(height: 30),
                      _buildTitle(),
                      const SizedBox(height: 14),
                      _buildRainbowBar(),
                      const SizedBox(height: 26),
                      _buildBouncingDots(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Logo dengan cincin gradasi yang berputar dan cahaya berwarna.
  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: _loop,
      builder: (context, child) {
        return Container(
          width: 176,
          height: 176,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(46),
            gradient: SweepGradient(
              transform: GradientRotation(_loop.value * 2 * math.pi),
              colors: const [
                Color(0xFF70E8DD),
                Color(0xFFFFD47C),
                Color(0xFFFF91C4),
                Color(0xFFB794F6),
                Color(0xFF70E8DD),
              ],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66FF579B),
                blurRadius: 48,
                spreadRadius: 2,
                offset: Offset(-8, 16),
              ),
              BoxShadow(
                color: Color(0x6622D3EE),
                blurRadius: 48,
                spreadRadius: 2,
                offset: Offset(8, -8),
              ),
            ],
          ),
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(42),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3B5BFF), Color(0xFF8B2FE8)],
          ),
        ),
        child: Image.asset(
          'assets/images/Logo-Name.png',
          fit: BoxFit.contain,
          semanticLabel: 'Logo E-Learning',
        ),
      ),
    );
  }

  /// Judul dengan teks gradasi (putih -> kuning muda -> pink muda).
  Widget _buildTitle() {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => const LinearGradient(
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFFFF3B0),
          Color(0xFFFFD1E8),
        ],
      ).createShader(bounds),
      child: const Text(
        'E-Learning',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Urbanist',
          fontSize: 38,
          fontWeight: FontWeight.w800,
          color: Color(0xFFFFFFFF),
          letterSpacing: -0.8,
          shadows: [
            Shadow(
              color: Color(0x33000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
      ),
    );
  }

  /// Garis kecil berwarna pelangi di bawah judul.
  Widget _buildRainbowBar() {
    return ExcludeSemantics(
      child: Container(
        width: 72,
        height: 5,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          gradient: const LinearGradient(
            colors: [
              Color(0xFF70E8DD),
              Color(0xFFFFD47C),
              Color(0xFFFF91C4),
            ],
          ),
        ),
      ),
    );
  }

  /// Tiga titik warna-warni yang memantul bergantian sebagai indikator memuat.
  Widget _buildBouncingDots() {
    const colors = [
      Color(0xFF70E8DD),
      Color(0xFFFFD47C),
      Color(0xFFFF91C4),
    ];
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _loop,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < colors.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Transform.translate(
                  offset: Offset(0, -8 * _bounce(_loop.value, i)),
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: colors[i],
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: colors[i].withAlpha(153),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Nilai 0..1 untuk lompatan titik ke-[index]; tiap titik tertunda sedikit.
  /// Loop 6 detik dipercepat 3x supaya pantulan terasa hidup.
  double _bounce(double t, int index) {
    final phase = (t * 3 - index * 0.12) % 1.0;
    return math.sin(phase * math.pi * 2).clamp(0.0, 1.0).toDouble();
  }
}

/// Lingkaran berwarna yang bergerak melayang mengikuti gelombang sinus.
class _FloatingBlob extends StatelessWidget {
  const _FloatingBlob({
    required this.t,
    required this.phase,
    required this.size,
    required this.color,
    this.top,
    this.bottom,
    this.left,
    this.right,
  });

  final double t;
  final double phase;
  final double size;
  final Color color;
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;

  @override
  Widget build(BuildContext context) {
    final angle = (t + phase) * 2 * math.pi;
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: Transform.translate(
            offset: Offset(math.sin(angle) * 14, math.cos(angle) * 18),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
