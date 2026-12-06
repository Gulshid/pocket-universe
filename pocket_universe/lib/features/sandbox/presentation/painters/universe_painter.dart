import 'package:flutter/material.dart';

import '../../domain/entities/celestial_body.dart';
import '../../domain/enums/celestial_body_type.dart';
import '../providers/camera_provider.dart';

class UniversePainter extends CustomPainter {
  final List<CelestialBody> bodies;
  final CameraState camera;
  final String? selectedBodyId;
  final Map<String, List<Offset>> trails;

  UniversePainter({
    required this.bodies,
    required this.camera,
    this.selectedBodyId,
    this.trails = const {},
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    canvas.save();

    canvas.translate(
      center.dx + camera.offset.dx,
      center.dy + camera.offset.dy,
    );

    canvas.scale(camera.zoom);

    for (final body in bodies) {
      final points = trails[body.id];
      if (points == null || points.length < 2) continue;
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      path.lineTo(body.x, body.y);
      canvas.drawPath(path, Paint()
        ..color = Color(body.colorValue).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 / camera.zoom);
    }

    for (final body in bodies) {
      final position = Offset(body.x, body.y);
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

      // Celestial body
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

      // Selection indicator
      if (body.id == selectedBodyId) {
        _drawSelectionRing(
          canvas,
          position,
          body.radius,
        );
      }

      // Body label
      final textPainter = TextPainter(
        text: TextSpan(
          text: body.name,
          style: TextStyle(
            color: body.id == selectedBodyId
                ? const Color(0xFF22D3EE)
                : Colors.white70,
            fontSize: 11 / camera.zoom,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          position.dx - textPainter.width / 2,
          position.dy +
              body.radius +
              (12 / camera.zoom),
        ),
      );

      textPainter.dispose();
    }

    canvas.restore();
  }

  void _drawSelectionRing(
    Canvas canvas,
    Offset position,
    double radius,
  ) {
    final ringPaint = Paint()
      ..color = const Color(0xFF22D3EE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 / camera.zoom;

    canvas.drawCircle(
      position,
      radius + (6 / camera.zoom),
      ringPaint,
    );

    final outerPaint = Paint()
      ..color = const Color(0xFF22D3EE)
          .withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / camera.zoom;

    canvas.drawCircle(
      position,
      radius + (10 / camera.zoom),
      outerPaint,
    );
  }

  @override
  bool shouldRepaint(
    covariant UniversePainter oldDelegate,
  ) {
    return oldDelegate.bodies != bodies ||
        oldDelegate.camera.offset != camera.offset ||
        oldDelegate.camera.zoom != camera.zoom ||
        oldDelegate.selectedBodyId != selectedBodyId ||
        oldDelegate.trails != trails;
  }
}