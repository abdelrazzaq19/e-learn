// lib/ui/splash/splash_page.dart

import 'package:auto_route/annotations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';

@RoutePage()
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      backgroundColor: const Color(0xFF5142F5),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Gradasi warna tanpa memerlukan gambar latar tambahan.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF246BFD),
                  Color(0xFF5142F5),
                  Color(0xFF902AF5),
                  Color(0xFFFF579B),
                ],
                stops: [0.0, 0.35, 0.7, 1.0],
              ),
            ),
          ),

          // Dekorasi lingkaran di sudut halaman.
          const Positioned(
            top: -100,
            left: -100,
            child: _SplashCircle(
              size: 300,
              color: Color(0x2638BDF8),
            ),
          ),
          const Positioned(
            top: -60,
            right: -80,
            child: _SplashCircle(
              size: 240,
              color: Color(0x405EEAD4),
            ),
          ),
          const Positioned(
            bottom: -120,
            left: -100,
            child: _SplashCircle(
              size: 340,
              color: Color(0x26C084FC),
            ),
          ),
          const Positioned(
            bottom: -80,
            right: -100,
            child: _SplashCircle(
              size: 300,
              color: Color(0x33FDBA74),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 40,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 160,
                      height: 160,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: const Color(0x1AFFFFFF),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: const Color(0x40FFFFFF),
                          width: 1.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x26000000),
                            blurRadius: 32,
                            offset: Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/Logo-Name.png',
                        fit: BoxFit.contain,
                        semanticLabel: 'Logo E-Learning',
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'E-Learning',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFFFFFF),
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _SplashAccent(color: Color(0xFF70E8DD)),
                        SizedBox(width: 8),
                        _SplashAccent(color: Color(0xFFFFD47C)),
                        SizedBox(width: 8),
                        _SplashAccent(color: Color(0xFFFF91C4)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashCircle extends StatelessWidget {
  const _SplashCircle({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _SplashAccent extends StatelessWidget {
  const _SplashAccent({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
