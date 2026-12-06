import 'dart:math' as math;
import '../entities/celestial_body.dart';

/// Pure Dart, softened Newtonian gravity in normalized sandbox units.
class GravityEngine {
  static const double gravitationalConstant = 1;
  static const double softening = 2;
  static const double fixedStep = 0.05;

  List<CelestialBody> step(List<CelestialBody> bodies, double dt) {
    if (bodies.isEmpty) return bodies;
    final a = _accelerations(bodies);
    // Velocity Verlet: half kick, drift, half kick.
    final moved = List<CelestialBody>.generate(bodies.length, (i) {
      final b = bodies[i];
      final vx = b.velocityX + a[i].x * dt / 2;
      final vy = b.velocityY + a[i].y * dt / 2;
      return b.copyWith(x: b.x + vx * dt, y: b.y + vy * dt,
          velocityX: vx, velocityY: vy);
    });
    final next = _accelerations(moved);
    for (var i = 0; i < moved.length; i++) {
      final b = moved[i];
      moved[i] = b.copyWith(velocityX: b.velocityX + next[i].x * dt / 2,
          velocityY: b.velocityY + next[i].y * dt / 2);
    }
    return _mergeCollisions(moved);
  }

  List<({double x, double y})> _accelerations(List<CelestialBody> bodies) {
    final ax = List<double>.filled(bodies.length, 0);
    final ay = List<double>.filled(bodies.length, 0);
    for (var i = 0; i < bodies.length; i++) {
      for (var j = i + 1; j < bodies.length; j++) {
        final dx = bodies[j].x - bodies[i].x;
        final dy = bodies[j].y - bodies[i].y;
        final r2 = dx * dx + dy * dy + softening * softening;
        final factor = gravitationalConstant / (r2 * math.sqrt(r2));
        ax[i] += factor * bodies[j].mass * dx;
        ay[i] += factor * bodies[j].mass * dy;
        ax[j] -= factor * bodies[i].mass * dx;
        ay[j] -= factor * bodies[i].mass * dy;
      }
    }
    return List.generate(bodies.length, (i) => (x: ax[i], y: ay[i]));
  }

  /// Inelastic merging: preserves mass and linear momentum, not energy.
  List<CelestialBody> _mergeCollisions(List<CelestialBody> bodies) {
    final result = [...bodies];
    var merged = true;
    while (merged) {
      merged = false;
      outer:
      for (var i = 0; i < result.length; i++) {
        for (var j = i + 1; j < result.length; j++) {
          final a = result[i], b = result[j];
          final dx = a.x - b.x, dy = a.y - b.y;
          final radius = a.radius + b.radius;
          if (dx * dx + dy * dy > radius * radius) continue;
          final mass = a.mass + b.mass;
          final primary = a.mass >= b.mass ? a : b;
          result[i] = primary.copyWith(
            mass: mass,
            radius: math.sqrt(a.radius * a.radius + b.radius * b.radius),
            x: (a.x * a.mass + b.x * b.mass) / mass,
            y: (a.y * a.mass + b.y * b.mass) / mass,
            velocityX: (a.velocityX * a.mass + b.velocityX * b.mass) / mass,
            velocityY: (a.velocityY * a.mass + b.velocityY * b.mass) / mass,
          );
          result.removeAt(j);
          merged = true;
          break outer;
        }
      }
    }
    return result;
  }
}
