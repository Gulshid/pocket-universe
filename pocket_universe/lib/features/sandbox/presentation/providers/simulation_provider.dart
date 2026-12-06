import 'dart:ui';
import '../../domain/entities/celestial_body.dart';
import '../../data/datasources/sample_universe.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/physics/gravity_engine.dart';
import 'universe_provider.dart';
import 'selection_provider.dart';
import 'camera_provider.dart';

class SimulationState {
  final bool running;
  final double speed;
  final double elapsed;
  final bool showTrails;
  final Map<String, List<Offset>> trails;
  const SimulationState({this.running = false, this.speed = 1,
    this.elapsed = 0, this.showTrails = true, this.trails = const {}});
  SimulationState copyWith({bool? running, double? speed, double? elapsed,
    bool? showTrails, Map<String, List<Offset>>? trails}) => SimulationState(
      running: running ?? this.running, speed: speed ?? this.speed,
      elapsed: elapsed ?? this.elapsed, showTrails: showTrails ?? this.showTrails,
      trails: trails ?? this.trails);
}

final simulationProvider = NotifierProvider<SimulationNotifier, SimulationState>(SimulationNotifier.new);

class SimulationNotifier extends Notifier<SimulationState> {
  final _engine = GravityEngine();
  List<CelestialBody> _initialBodies = SampleUniverse.bodies;
  double _initialZoom = 0.55;
  String? experimentTitle;
  double _accumulator = 0;
  double _trailClock = 0;
  static const _maxTrailPoints = 400;
  @override
  SimulationState build() => const SimulationState();

  void pause() => state = state.copyWith(running: false);
  void invalidateTrail(String id) {
    final trails = Map<String, List<Offset>>.of(state.trails)..remove(id);
    state = state.copyWith(trails: Map.unmodifiable(trails));
  }
  void loadWorld(List<CelestialBody> bodies, {double zoom = 0.55, String? title}) {
    _initialBodies = List.unmodifiable(bodies);
    _initialZoom = zoom;
    experimentTitle = title;
    restartWorld();
  }
  void restoreSnapshot(List<CelestialBody> bodies, {required double elapsed, required double zoom, required double speed, required bool showTrails, required String title}) {
    loadWorld(bodies, zoom: zoom, title: title);
    state = state.copyWith(elapsed: elapsed, speed: speed, showTrails: showTrails);
  }
  void restartWorld() {
    _accumulator = 0;
    _trailClock = 0;
    ref.read(universeProvider.notifier).replaceBodies(_initialBodies);
    ref.read(selectionProvider.notifier).clearSelection();
    ref.read(cameraProvider.notifier).setCamera(offset: Offset.zero, zoom: _initialZoom);
    state = const SimulationState();
  }
  void clearWorld() {
    _initialBodies = const [];
    _initialZoom = 0.55;
    experimentTitle = null;
    _accumulator = 0;
    _trailClock = 0;
    ref.read(universeProvider.notifier).clearUniverse();
    ref.read(selectionProvider.notifier).clearSelection();
    ref.read(cameraProvider.notifier).resetCamera();
    state = const SimulationState();
  }
  void toggleRunning() => state = state.copyWith(running: !state.running);
  void setSpeed(double speed) => state = state.copyWith(speed: speed.clamp(0.25, 4).toDouble());
  void toggleTrails() => state = state.copyWith(showTrails: !state.showTrails);
  void reset() => loadWorld(SampleUniverse.bodies);
  void advance(double realSeconds) {
    if (!state.running || realSeconds <= 0) return;
    _accumulator += realSeconds.clamp(0.0, 0.1).toDouble() * state.speed * 10;
    _advance();
  }
  void stepOnce() {
    if (state.running) return;
    _accumulator += GravityEngine.fixedStep;
    _advance();
  }
  void _advance() {
    var bodies = ref.read(universeProvider);
    var elapsed = state.elapsed;
    var changed = false;
    final trails = Map<String, List<Offset>>.of(state.trails);
    while (_accumulator >= GravityEngine.fixedStep) {
      bodies = _engine.step(bodies, GravityEngine.fixedStep);
      _accumulator -= GravityEngine.fixedStep;
      elapsed += GravityEngine.fixedStep;
      _trailClock += GravityEngine.fixedStep;
      changed = true;
      if (_trailClock >= 0.5) {
        _trailClock -= 0.5;
        for (final b in bodies) {
          final points = [...?trails[b.id], Offset(b.x, b.y)];
          if (points.length > _maxTrailPoints) points.removeAt(0);
          trails[b.id] = List.unmodifiable(points);
        }
      }
    }
    if (!changed) return;
    final ids = bodies.map((b) => b.id).toSet();
    trails.removeWhere((id, _) => !ids.contains(id));
    ref.read(universeProvider.notifier).replaceBodies(bodies);
    final selected = ref.read(selectionProvider);
    if (selected != null && !ids.contains(selected)) {
      ref.read(selectionProvider.notifier).clearSelection();
    }
    state = state.copyWith(elapsed: elapsed, trails: Map.unmodifiable(trails));
  }
}
