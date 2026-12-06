import '../../sandbox/domain/entities/celestial_body.dart';
import '../../sandbox/domain/enums/celestial_body_type.dart';
import '../../sandbox/data/datasources/sample_universe.dart';

class Experiment {
  final String id, title, description, observation;
  final List<CelestialBody> bodies;
  final double zoom;
  const Experiment(this.id, this.title, this.description, this.observation, this.bodies, {this.zoom = 0.55});
}

class Experiments {
  static const all = <Experiment>[
    Experiment('solar', 'Sun, Earth & Moon', 'A miniature three-body system.', 'Watch the moon move relative to its planet. These are scaled fictional values.', SampleUniverse.bodies),
    Experiment('binary', 'Binary stars', 'Two equal stars orbit their shared center.', 'Notice that neither star is stationary.', [
      CelestialBody(id:'a', name:'Alpha', type:CelestialBodyType.star, mass:5000, radius:25, x:-90, y:0, velocityY:-3.7268, colorValue:0xFFFFB300),
      CelestialBody(id:'b', name:'Beta', type:CelestialBodyType.star, mass:5000, radius:25, x:90, y:0, velocityY:3.7268, colorValue:0xFF80DEEA),
    ]),
    Experiment('collision', 'Planet collision', 'Two planets approach head-on.', 'Observe the merged body: mass and momentum are conserved, kinetic energy is not.', [
      CelestialBody(id:'a', name:'Ruby', type:CelestialBodyType.planet, mass:100, radius:18, x:-100, y:0, velocityX:8, colorValue:0xFFEF5350),
      CelestialBody(id:'b', name:'Azure', type:CelestialBodyType.planet, mass:100, radius:18, x:100, y:0, velocityX:-8, colorValue:0xFF42A5F5),
    ]),
    Experiment('escape', 'Escape velocity', 'Compare bound and escaping trajectories.', 'The faster body begins above the approximate escape speed; follow it by panning or zooming out.', [
      CelestialBody(id:'s', name:'Helios', type:CelestialBodyType.star, mass:10000, radius:30, x:0, y:0, colorValue:0xFFFFB300),
      CelestialBody(id:'p', name:'Orbiter', type:CelestialBodyType.planet, mass:1, radius:9, x:140, y:0, velocityY:8.45, colorValue:0xFF66BB6A),
      CelestialBody(id:'c', name:'Voyager', type:CelestialBodyType.comet, mass:0.2, radius:4, x:-140, y:0, velocityY:-15, colorValue:0xFF80DEEA),
    ]),
    Experiment('ringed', 'Ringed giant', 'A giant planet with a small orbiting moon.', 'The ring is decorative; only the two bodies participate in gravity.', [
      CelestialBody(id:'saturn', name:'Saturn', type:CelestialBodyType.planet, mass:5000, radius:34, x:0, y:0, colorValue:0xFFE0BD83),
      CelestialBody(id:'m', name:'Titan', type:CelestialBodyType.moon, mass:1, radius:7, x:140, y:0, velocityY:5.976, colorValue:0xFFB0BEC5),
    ]),
    Experiment('blackhole', 'Compact massive object', 'A comet passes a massive dark body.', 'This is a Newtonian flyby, not a model of an event horizon or relativity.', [
      CelestialBody(id:'h', name:'Abyss', type:CelestialBodyType.blackHole, mass:20000, radius:15, x:0, y:0, colorValue:0xFF9575CD),
      CelestialBody(id:'c', name:'Comet', type:CelestialBodyType.comet, mass:1, radius:5, x:-220, y:100, velocityX:15, colorValue:0xFF80DEEA),
    ]),
  ];
}
