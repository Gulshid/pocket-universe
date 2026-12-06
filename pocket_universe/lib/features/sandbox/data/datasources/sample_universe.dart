import '../../domain/entities/celestial_body.dart';
import '../../domain/enums/celestial_body_type.dart';

class SampleUniverse {
  static const List<CelestialBody> bodies = [
    CelestialBody(
      id: 'sun',
      name: 'Sun',
      type: CelestialBodyType.star,
      mass: 10000,
      radius: 35,
      x: 0,
      y: 0,
      colorValue: 0xFFFFB300,
    ),
    CelestialBody(
      id: 'earth',
      name: 'Earth',
      type: CelestialBodyType.planet,
      mass: 10,
      radius: 14,
      x: 150,
      y: 0,
      colorValue: 0xFF2196F3,
    ),
    CelestialBody(
      id: 'moon',
      name: 'Moon',
      type: CelestialBodyType.moon,
      mass: 1,
      radius: 5,
      x: 180,
      y: -25,
      colorValue: 0xFFB0BEC5,
    ),
  ];
}