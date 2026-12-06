import '../enums/celestial_body_type.dart';
import 'celestial_body.dart';

class BodyTemplate {
  static CelestialBody create(CelestialBodyType type, String id,
      {double x = 0, double y = 0}) {
    final (name, mass, radius, color) = switch (type) {
      CelestialBodyType.star => ('Star', 10000.0, 35.0, 0xFFFFB300),
      CelestialBodyType.planet => ('Planet', 100.0, 14.0, 0xFF2196F3),
      CelestialBodyType.moon => ('Moon', 1.0, 5.0, 0xFFB0BEC5),
      CelestialBodyType.asteroid => ('Asteroid', 0.1, 3.0, 0xFF8D6E63),
      CelestialBodyType.comet => ('Comet', 0.2, 4.0, 0xFF80DEEA),
      CelestialBodyType.blackHole => ('Black hole', 20000.0, 12.0, 0xFF9575CD),
    };
    return CelestialBody(id: id, name: name, type: type, mass: mass,
      radius: radius, x: x, y: y, colorValue: color);
  }
}
