import '../../../../core/theme/app_theme.dart';
import 'dart:math' as math;
import '../providers/visualization_provider.dart';
import '../../domain/physics/gravity_engine.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/celestial_body.dart';
import '../../domain/enums/celestial_body_type.dart';
import '../providers/camera_provider.dart';

class UniversePainter extends CustomPainter {
  final List<CelestialBody> bodies;
  final CameraState camera;
  final VisualizationState visualization;
  final String? selectedBodyId;
  final Map<String, List<Offset>> trails;

  UniversePainter({
    required this.bodies,
    required this.camera,
    this.visualization = const VisualizationState(),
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
    if (visualization.grid) {
      final origin = center + camera.offset;
      final left = -origin.dx / camera.zoom;
      final top = -origin.dy / camera.zoom;
      final right = left + size.width / camera.zoom;
      final bottom = top + size.height / camera.zoom;
      final spacing = camera.zoom < 0.5 ? 200.0 : 100.0;
      final paint = Paint()..color = Colors.white.withValues(alpha: 0.09)..strokeWidth = 1 / camera.zoom;
      for (double x = (left / spacing).floorToDouble() * spacing; x <= right; x += spacing) {
        canvas.drawLine(Offset(x, top), Offset(x, bottom), paint);
      }
      for (double y = (top / spacing).floorToDouble() * spacing; y <= bottom; y += spacing) {
        canvas.drawLine(Offset(left, y), Offset(right, y), paint);
      }
    }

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

      if (visualization.detailed) _drawExtras(canvas, body, position, color);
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

      if (visualization.detailed) _drawSurface(canvas, body, position, color);
      if (visualization.velocity) {
        _arrow(canvas, position, Offset(body.velocityX, body.velocityY), AppTheme.velocityVector, 5);
      }
      if (visualization.gravity) {
        var acceleration = Offset.zero;
        for (final other in bodies) {
          if (other.id == body.id) continue;
          final delta = Offset(other.x - body.x, other.y - body.y);
          final r2 = delta.distanceSquared + GravityEngine.softening * GravityEngine.softening;
          acceleration += delta * (GravityEngine.gravitationalConstant * other.mass / (r2 * math.sqrt(r2)));
        }
        _arrow(canvas, position, acceleration, AppTheme.gravityVector, 70);
      }
      // Selection indicator
      if (body.id == selectedBodyId) {
        _drawSelectionRing(
          canvas,
          position,
          body.radius,
        );
      }

      if (!visualization.labels && body.id != selectedBodyId) continue;
      // Body label
      final textPainter = TextPainter(
        text: TextSpan(
          text: body.name,
          style: TextStyle(
            color: body.id == selectedBodyId
                ? AppTheme.secondary
                : AppTheme.textSecondary,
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

  void _arrow(Canvas canvas, Offset origin, Offset vector, Color color, double scale) {
    final magnitude = vector.distance;
    if (magnitude < 0.000001 || !magnitude.isFinite) return;
    final unit = vector / magnitude;
    final length = (magnitude * scale).clamp(5.0, 75.0).toDouble() / camera.zoom;
    final end = origin + unit * length;
    final side = Offset(-unit.dy, unit.dx);
    final paint = Paint()..color = color..strokeWidth = 1.5 / camera.zoom..strokeCap = StrokeCap.round;
    canvas.drawLine(origin, end, paint);
    canvas.drawLine(end, end - unit * (6 / camera.zoom) + side * (3 / camera.zoom), paint);
    canvas.drawLine(end, end - unit * (6 / camera.zoom) - side * (3 / camera.zoom), paint);
  }

  void _drawExtras(Canvas canvas, CelestialBody body, Offset p, Color color) {
    final r = body.radius;
    if (body.type == CelestialBodyType.comet) {
      final velocity = Offset(body.velocityX, body.velocityY);
      if (velocity.distance > 0.001) {
        final direction = velocity / velocity.distance;
        final end = p - direction * r * 8;
        final side = Offset(-direction.dy, direction.dx) * r;
        final path = Path()..moveTo(p.dx + side.dx, p.dy + side.dy)..lineTo(end.dx, end.dy)..lineTo(p.dx - side.dx, p.dy - side.dy)..close();
        canvas.drawPath(path, Paint()..shader = LinearGradient(colors: [color.withValues(alpha: .65), color.withValues(alpha: 0)]).createShader(Rect.fromPoints(p - Offset(r*8,r*8), p + Offset(r*8,r*8))));
      }
    }
    if (body.type == CelestialBodyType.blackHole || (body.type == CelestialBodyType.planet && body.name.toLowerCase().contains('saturn'))) {
      canvas.save(); canvas.translate(p.dx,p.dy); canvas.rotate(-0.25);
      for (var i = 0; i < 3; i++) {
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: r*(3.3+i*.45), height: r*(.85+i*.13)), Paint()..color = color.withValues(alpha: .5-i*.1)..style = PaintingStyle.stroke..strokeWidth = r*.13);
      }
      canvas.restore();
    }
  }

  void _drawSurface(Canvas canvas, CelestialBody body, Offset p, Color color) {
    final r = body.radius;
    if (body.type == CelestialBodyType.blackHole) {
      canvas.drawCircle(p, r*.92, Paint()..color = AppTheme.spaceBlack);
      canvas.drawCircle(p, r, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = r*.12);
      return;
    }
    if (body.type != CelestialBodyType.planet && body.type != CelestialBodyType.moon && body.type != CelestialBodyType.asteroid) return;
    canvas.save(); canvas.clipPath(Path()..addOval(Rect.fromCircle(center:p,radius:r)));
    final random = math.Random(body.id.codeUnits.fold<int>(0,(a,b)=>a*31+b));
    for (var i=0;i<12;i++) {
      final q = p + Offset((random.nextDouble()*2-1)*r,(random.nextDouble()*2-1)*r);
      final shade = i.isEven ? Colors.white : Colors.black;
      canvas.drawOval(Rect.fromCenter(center:q,width:r*(.2+random.nextDouble()*.7),height:r*(.12+random.nextDouble()*.3)), Paint()..color=shade.withValues(alpha:.12));
    }
    canvas.restore();
  }

  void _drawSelectionRing(
    Canvas canvas,
    Offset position,
    double radius,
  ) {
    final ringPaint = Paint()
      ..color = AppTheme.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 / camera.zoom;

    canvas.drawCircle(
      position,
      radius + (6 / camera.zoom),
      ringPaint,
    );

    final outerPaint = Paint()
      ..color = AppTheme.secondary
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
        oldDelegate.trails != trails || oldDelegate.visualization != visualization;
  }
}