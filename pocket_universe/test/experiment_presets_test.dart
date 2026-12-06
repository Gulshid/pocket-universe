import 'package:flutter_test/flutter_test.dart';
import '../lib/features/experiments/domain/experiment.dart';
import '../lib/features/sandbox/domain/physics/gravity_engine.dart';

void main() {
  test('presets have valid unique bodies with no initial overlap', () {
    for (final e in Experiments.all) {
      expect(e.bodies.isNotEmpty, isTrue);
      expect(e.bodies.map((b) => b.id).toSet().length, e.bodies.length);
      for (var i=0;i<e.bodies.length;i++) {
        final a=e.bodies[i];
        expect(a.mass, greaterThan(0)); expect(a.radius, greaterThan(0));
        for (final b in e.bodies.skip(i+1)) {
          final dx=a.x-b.x, dy=a.y-b.y;
          expect(dx*dx+dy*dy, greaterThan((a.radius+b.radius)*(a.radius+b.radius)));
        }
      }
    }
  });
  test('collision preset merges and conserves mass', () {
    var bodies=Experiments.all.firstWhere((e)=>e.id=='collision').bodies;
    for (var i=0;i<400;i++) { bodies=GravityEngine().step(bodies,GravityEngine.fixedStep); }
    expect(bodies.length,1); expect(bodies.single.mass,closeTo(200,1e-8));
  });
}
