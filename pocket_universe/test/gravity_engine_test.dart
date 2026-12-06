import 'package:flutter_test/flutter_test.dart';

import '../lib/features/sandbox/data/datasources/sample_universe.dart';
import '../lib/features/sandbox/domain/entities/celestial_body.dart';

void main() {
  final engine = GravityEngine();
  test(
    'empty universe stays empty',
    () => expect(engine.step([], 0.05), isEmpty),
  );
  test('isolated body moves with constant velocity', () {
    final body = SampleUniverse.bodies.first.copyWith(
      velocityX: 2,
      velocityY: 0,
    );
    final result = engine.step([body], 0.05).single;
    expect(result.x, closeTo(body.x + 0.1, 1e-10));
    expect(result.velocityX, 2);
  });
  test('gravity attracts and conserves linear momentum', () {
    final a = SampleUniverse.bodies.first.copyWith(velocityY: 0);
    final b = SampleUniverse.bodies[1].copyWith(velocityY: 0);
    final result = engine.step([a, b], 0.05);
    expect(result[0].velocityX, greaterThan(0));
    expect(result[1].velocityX, lessThan(0));
    expect(
      result.fold<double>(0, (sum, b) => sum + b.mass * b.velocityX),
      closeTo(0, 1e-8),
    );
  });
  test('collision merges and conserves mass and momentum', () {
    final a = SampleUniverse.bodies.first.copyWith(velocityX: 1, velocityY: 0);
    final b = SampleUniverse.bodies[1].copyWith(
      x: 10,
      velocityX: -1,
      velocityY: 0,
    );
    final result = engine.step([a, b], 0.05).single;
    expect(result.mass, a.mass + b.mass);
    expect(result.mass * result.velocityX, closeTo(a.mass - b.mass, 1e-7));
  });
  test('sample simulation remains finite', () {
    List<CelestialBody> bodies = SampleUniverse.bodies;
    for (var i = 0; i < 4000; i++) {
      bodies = engine.step(bodies, GravityEngine.fixedStep);
    }
    expect(bodies.length, 3);
    expect(
      bodies.every(
        (b) =>
            b.x.isFinite &&
            b.y.isFinite &&
            b.velocityX.isFinite &&
            b.velocityY.isFinite,
      ),
      isTrue,
    );
  });
}
