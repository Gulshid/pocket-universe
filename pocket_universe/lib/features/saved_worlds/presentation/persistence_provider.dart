import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../sandbox/presentation/providers/camera_provider.dart';
import '../../sandbox/presentation/providers/simulation_provider.dart';
import '../../sandbox/presentation/providers/universe_provider.dart';
import '../../sandbox/presentation/providers/visualization_provider.dart';
import '../data/world_store.dart';
import '../domain/world_snapshot.dart';

final worldStoreProvider = FutureProvider<WorldStore>((ref) => WorldStore.open());
final autosaveProvider = NotifierProvider<AutosaveNotifier,bool>(AutosaveNotifier.new);
class AutosaveNotifier extends Notifier<bool> {
  @override bool build() => true;
  void setEnabled(bool value) => state = value;
}
final persistenceProvider = Provider<Persistence>((ref) => Persistence(ref));
class Persistence {
  final Ref ref;
  Persistence(this.ref);
  Future<void> _queue = Future.value();
  WorldSnapshot capture(String name) {
    final sim = ref.read(simulationProvider); final camera = ref.read(cameraProvider);
    return WorldSnapshot(name: name, bodies: ref.read(universeProvider), elapsed: sim.elapsed,
      zoom: camera.zoom, offsetX: camera.offset.dx, offsetY: camera.offset.dy,
      speed: sim.speed, showTrails: sim.showTrails);
  }
  void restore(WorldSnapshot world) {
    ref.read(simulationProvider.notifier).restoreSnapshot(world.bodies, elapsed: world.elapsed,
      zoom: world.zoom, speed: world.speed, showTrails: world.showTrails, title: world.name);
    ref.read(cameraProvider.notifier).setCamera(offset: Offset(world.offsetX,world.offsetY), zoom: world.zoom);
  }
  Future<void> autosave() {
    if (!ref.read(autosaveProvider)) return Future.value();
    final snapshot = capture('Last session');
    final store = ref.read(worldStoreProvider.future);
    final task = _queue.then((_) async { await (await store).save(snapshot,id:'autosave'); });
    _queue = task.then<void>((_) {}, onError: (Object e, StackTrace s) {});
    return task;
  }
  Future<void> clearRecovery() async {
    final store = ref.read(worldStoreProvider.future);
    final task = _queue.then((_) async { await (await store).delete('autosave'); });
    _queue = task.then<void>((_) {}, onError: (Object e, StackTrace s) {});
    await task;
  }
  Future<void> saveSettings() async {
    final v = ref.read(visualizationProvider);
    final values = {'labels':v.labels,'velocity':v.velocity,'gravity':v.gravity,'grid':v.grid,'detailed':v.detailed,'autosave':ref.read(autosaveProvider)};
    final store = ref.read(worldStoreProvider.future);
    final task = _queue.then((_) async { await (await store).saveSettings(values); });
    _queue = task.then<void>((_) {}, onError: (Object e, StackTrace s) {});
    await task;
  }
  Future<void> loadSettings() async {
    final v = await (await ref.read(worldStoreProvider.future)).settings();
    bool flag(String key,bool fallback) => v[key] is bool ? v[key] as bool : fallback;
    ref.read(visualizationProvider.notifier).update(VisualizationState(labels:flag('labels',true), velocity:flag('velocity',false),gravity:flag('gravity',false),grid:flag('grid',false),detailed:flag('detailed',true)));
    ref.read(autosaveProvider.notifier).setEnabled(flag('autosave',true));
  }
}
