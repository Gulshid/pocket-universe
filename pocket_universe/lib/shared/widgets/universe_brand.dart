import '../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

class UniverseBrand extends StatelessWidget {
  final double size;
  const UniverseBrand({super.key, this.size = 160});
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'PocketUniverse orbital logo', image: true,
    child: SizedBox.square(dimension: size, child: CustomPaint(painter: _BrandPainter())),
  );
}
class _BrandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 200);
    final center = const Offset(100, 100);
    final glow = Paint()..shader = const RadialGradient(colors: [AppTheme.brandGlow, AppTheme.brandGlowClear]).createShader(Rect.fromCircle(center: center, radius: 95));
    canvas.drawCircle(center, 95, glow);
    for (var i = 0; i < 30; i++) {
      canvas.drawCircle(Offset(12 + (i * 47.3) % 176, 12 + (i * 73.7) % 176), i % 5 == 0 ? 1.2 : .6, Paint()..color = const Color(0x99FFFFFF));
    }
    canvas.save();
    canvas.translate(100, 100);
    canvas.rotate(-math.pi / 6);
    for (final r in [48.0, 78.0]) {
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * 1.08), Paint()..color = AppTheme.brandOrbit..style = PaintingStyle.stroke..strokeWidth = 1.8);
    }
    canvas.drawCircle(const Offset(78, 0), 9, Paint()..color = AppTheme.secondary);
    canvas.drawCircle(const Offset(-48, 0), 6, Paint()..color = const Color(0xFFFBBF24));
    canvas.restore();
    canvas.drawCircle(center, 26, Paint()..shader = const RadialGradient(center: Alignment(-.4,-.4), colors: [AppTheme.brandHighlight, AppTheme.primary, AppTheme.brandShadow]).createShader(Rect.fromCircle(center: center, radius: 26)));
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _BrandPainter oldDelegate) => false;
}
