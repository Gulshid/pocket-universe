import '../enums/celestial_body_type.dart';

class CelestialBody {
  final String id;
  final String name;
  final CelestialBodyType type;

  final double mass;
  final double radius;

  final double x;
  final double y;

  final double velocityX;
  final double velocityY;

  final int colorValue;

  const CelestialBody({
    required this.id,
    required this.name,
    required this.type,
    required this.mass,
    required this.radius,
    required this.x,
    required this.y,
    required this.colorValue,
    this.velocityX = 0,
    this.velocityY = 0,
  });

  CelestialBody copyWith({
    String? id,
    String? name,
    CelestialBodyType? type,
    double? mass,
    double? radius,
    double? x,
    double? y,
    double? velocityX,
    double? velocityY,
    int? colorValue,
  }) {
    return CelestialBody(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      mass: mass ?? this.mass,
      radius: radius ?? this.radius,
      x: x ?? this.x,
      y: y ?? this.y,
      velocityX: velocityX ?? this.velocityX,
      velocityY: velocityY ?? this.velocityY,
      colorValue: colorValue ?? this.colorValue,
    );
  }
}