import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/features/sandbox/data/datasources/sample_universe.dart';
import '../lib/features/saved_worlds/domain/world_snapshot.dart';
import '../lib/features/saved_worlds/data/world_store.dart';
void main() {
  final world = WorldSnapshot(name:'Test', bodies:SampleUniverse.bodies, elapsed:42, zoom:2, offsetX:10, speed:2, showTrails:false);
  test('Snapshot round trip preserves simulation properties', () {
    final copy = WorldSnapshot.decode(world.encode());
    expect(copy.encode(), world.encode());
    expect(copy.bodies.first.velocityY, world.bodies.first.velocityY);
  });
  test('Reject unsupported and malformed JSON', () {
    expect(() => WorldSnapshot.decode('{}'), throwsFormatException);
    expect(() => WorldSnapshot.decode('not JSON'), throwsFormatException);
  });
  test('Reject duplicate body IDs', () {
    final bad = WorldSnapshot(name:'Bad',bodies:[world.bodies.first,world.bodies.first]);
    expect(() => WorldSnapshot.decode(bad.encode()), throwsFormatException);
  });
  test('Empty world survives round trip', () {
    expect(WorldSnapshot.decode(WorldSnapshot(name:'Empty',bodies:[]).encode()).bodies,isEmpty);
  });
  test('Save, rename, autosave, settings and delete', () async {
    final dir = await Directory.systemTemp.createTemp('pocket_test');
    try {
      final store = WorldStore(dir);
      final id = await store.save(world);
      expect(await store.listIds(),[id]);
      await store.save(world.renamed('Renamed'),id:id);
      expect(WorldSnapshot.decode((await store.read(id))!).name,'Renamed');
      await store.save(world,id:'autosave');
      await store.saveSettings({'autosave':false});
      expect(await store.listIds(),[id]);
      expect((await store.settings())['autosave'],false);
      await store.delete(id);
      expect(await store.listIds(),isEmpty);
    } finally { await dir.delete(recursive:true); }
  });
}
