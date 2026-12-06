import 'package:flutter/material.dart';

import '../../domain/entities/celestial_body.dart';
import '../../domain/enums/celestial_body_type.dart';

class UniversePainter extends CustomPainter {
  final List<CelestialBody> bodies;

  UniversePainter({
    required this.bodies,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    for (final body in bodies) {
      final position = center + Offset(body.x, body.y);

      final color = Color(body.colorValue);

      // Star glow
      if (body.type == CelestialBodyType.star) {
        final glowPaint = Paint()
          ..color = color.withValues(alpha: 0.4)
          ..maskFilter = const MaskFilter.blur(
            BlurStyle.normal,
            25,
          );

        canvas.drawCircle(
          position,
          body.radius * 1.5,
          glowPaint,
        );
      }

      // Celestial body gradient
      final bodyPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.4),
          colors: [
            Color.lerp(color, Colors.white, 0.5)!,
            color,
            Color.lerp(color, Colors.black, 0.6)!,
          ],
        ).createShader(
          Rect.fromCircle(
            center: position,
            radius: body.radius,
          ),
        );

      canvas.drawCircle(
        position,
        body.radius,
        bodyPaint,
      );

      // Body name
      final textPainter = TextPainter(
        text: TextSpan(
          text: body.name,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          position.dx - textPainter.width / 2,
          position.dy + body.radius + 8,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant UniversePainter oldDelegate,
  ) {
    return oldDelegate.bodies != bodies;
  }
}