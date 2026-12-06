import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  final bool showWelcome;

  const SplashScreen({
    super.key,
    required this.showWelcome,
  });

  @override
  State<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _orbitController;
  late final AnimationController _introController;

  @override
  void initState() {
    super.initState();

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(
      const Duration(milliseconds: 2500),
    );

    if (!mounted) return;

    context.go(widget.showWelcome ? '/welcome' : '/');
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(
            painter: _StarfieldPainter(),
          ),

          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),

                FadeTransition(
                  opacity: _introController,
                  child: ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.75,
                      end: 1.0,
                    ).animate(
                      CurvedAnimation(
                        parent: _introController,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          width: 230,
                          height: 230,
                          child: CustomPaint(
                            painter: _OrbitPainter(
                              _orbitController,
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Pocket',
                                style: TextStyle(
                                  color: AppTheme.text,
                                ),
                              ),
                              TextSpan(
                                text: 'Universe',
                                style: TextStyle(
                                  color: AppTheme.primary,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.2,
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'CREATE. SIMULATE. EXPLORE.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 10,
                            letterSpacing: 2.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(flex: 3),

                const SizedBox(
                  width: 140,
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor:
                        AppTheme.elevatedSurface,
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.all(
                      Radius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'INITIALIZING UNIVERSE',
                  style: TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 10,
                    letterSpacing: 2,
                  ),
                ),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  final Animation<double> animation;

  _OrbitPainter(this.animation)
      : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final scale = size.shortestSide / 220;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    // Aurora glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTheme.primary.withValues(alpha: 0.22),
          AppTheme.primary.withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset.zero,
          radius: 110,
        ),
      );

    canvas.drawCircle(Offset.zero, 110, glowPaint);

    canvas.save();
    canvas.rotate(-math.pi / 6);

    final orbitPaint = Paint()
      ..color = AppTheme.secondary.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final angle = animation.value * 2 * math.pi;

    _drawOrbit(
      canvas,
      orbitPaint,
      radiusX: 85,
      radiusY: 46,
      angle: angle,
      planetRadius: 8,
      color: AppTheme.secondary,
    );

    _drawOrbit(
      canvas,
      orbitPaint,
      radiusX: 53,
      radiusY: 29,
      angle: -angle * 2 + math.pi,
      planetRadius: 5,
      color: const Color(0xFFFFCE83),
    );

    canvas.restore();

    // Central planet
    final planetPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.4, -0.4),
        colors: [
          Color(0xFFD5FFF4),
          AppTheme.primary,
          Color(0xFF07594D),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset.zero,
          radius: 32,
        ),
      );

    canvas.drawCircle(
      Offset.zero,
      32,
      planetPaint,
    );

    canvas.restore();
  }

  void _drawOrbit(
    Canvas canvas,
    Paint orbitPaint, {
    required double radiusX,
    required double radiusY,
    required double angle,
    required double planetRadius,
    required Color color,
  }) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radiusX * 2,
        height: radiusY * 2,
      ),
      orbitPaint,
    );

    final position = Offset(
      radiusX * math.cos(angle),
      radiusY * math.sin(angle),
    );

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        8,
      );

    canvas.drawCircle(
      position,
      planetRadius * 1.5,
      glowPaint,
    );

    canvas.drawCircle(
      position,
      planetRadius,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(
    covariant _OrbitPainter oldDelegate,
  ) {
    return oldDelegate.animation != animation;
  }
}

class _StarfieldPainter extends CustomPainter {
  const _StarfieldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final paint = Paint();

    for (int i = 0; i < 180; i++) {
      final position = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );

      paint.color = Colors.white.withValues(
        alpha: random.nextDouble() * 0.6 + 0.1,
      );

      canvas.drawCircle(
        position,
        random.nextDouble() * 1.1 + 0.2,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _StarfieldPainter oldDelegate,
  ) => false;
}