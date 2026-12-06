import 'package:flutter_test/flutter_test.dart';
import '../lib/features/sandbox/domain/entities/body_template.dart';
import '../lib/features/sandbox/domain/entities/body_validation.dart';
import '../lib/features/sandbox/domain/enums/celestial_body_type.dart';

void main() {
  test('All six templates have positive mass and radius', () {
    for (final type in CelestialBodyType.values) {
      final b = BodyTemplate.create(type, type.name, x: 20, y: -10);
      expect(b.type, type);
      expect(b.mass, greaterThan(0));
      expect(b.radius, greaterThan(0));
      expect(b.x, 20);
      expect(b.y, -10);
    }
  });
  test('Numeric validation rejects invalid and nonfinite values', () {
    for (final input in ['', 'abc', 'NaN', 'Infinity', '-1', '101']) {
      expect(BodyValidation.number(input, 0, 100), isNotNull);
    }
    expect(BodyValidation.number('25.5', 0, 100), isNull);
  });
  test('Overlap validation ignores the edited body itself', () {
    final a = BodyTemplate.create(CelestialBodyType.planet, 'a');
    final b = BodyTemplate.create(CelestialBodyType.moon, 'b', x: 10);
    expect(BodyValidation.overlaps(a, [a]), isFalse);
    expect(BodyValidation.overlaps(a, [b]), isTrue);
    expect(BodyValidation.overlaps(a, [b.copyWith(x: 100)]), isFalse);
  });
}
