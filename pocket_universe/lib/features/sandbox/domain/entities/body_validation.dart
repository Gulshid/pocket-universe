import 'celestial_body.dart';

class BodyValidation {
  static const maxBodies = 64;
  static String? number(String? text, double min, double max) {
    final value = double.tryParse(text?.trim() ?? '');
    if (value == null || !value.isFinite || value < min || value > max) {
      return 'Enter a number from $min to $max';
    }
    return null;
  }

  static bool overlaps(CelestialBody body, Iterable<CelestialBody> others) {
    return others.any((other) {
      if (other.id == body.id) return false;
      final dx = body.x - other.x, dy = body.y - other.y;
      final r = body.radius + other.radius;
      return dx * dx + dy * dy <= r * r;
    });
  }
}
