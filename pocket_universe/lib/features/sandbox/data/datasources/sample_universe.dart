import '../../domain/entities/celestial_body.dart';
import '../../domain/enums/celestial_body_type.dart';

class SampleUniverse {
  // Fictional scaled masses and initial velocities; not an astronomical model.
  // The moon starts on a retrograde orbit relative to Earth.
  static const List<CelestialBody> bodies = [
    CelestialBody(id: 'sun', name: 'Sun', type: CelestialBodyType.star,
      mass: 10000, radius: 35, x: 0, y: 0, velocityY: -0.345,
      colorValue: 0xFFFFB300),
    CelestialBody(id: 'earth', name: 'Earth', type: CelestialBodyType.planet,
      mass: 500, radius: 14, x: 220, y: 0, velocityY: 6.90,
      colorValue: 0xFF2196F3),
    CelestialBody(id: 'moon', name: 'Moon', type: CelestialBodyType.moon,
      mass: 1, radius: 5, x: 252, y: 0, velocityY: 2.96,
      colorValue: 0xFFB0BEC5),
  ];
}
