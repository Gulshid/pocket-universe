import '../../../../core/theme/app_theme.dart';
import 'dart:math';
import 'package:flutter/material.dart';

class SpaceBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()
      ..color = AppTheme.background;

    canvas.drawRect(
      Offset.zero & size,
      backgroundPaint,
    );

    final random = Random(42);

    for (int i = 0; i < 250; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;

      final radius = random.nextDouble() * 1.2 + 0.2;
      final opacity = random.nextDouble() * 0.8 + 0.2;

      final starPaint = Paint()
        ..color = Colors.white.withValues(alpha: opacity);

      canvas.drawCircle(
        Offset(x, y),
        radius,
        starPaint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant SpaceBackgroundPainter oldDelegate,
  ) {
    return false;
  }
}