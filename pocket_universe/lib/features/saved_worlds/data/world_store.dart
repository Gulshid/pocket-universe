import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../domain/world_snapshot.dart';

class WorldStore {
  final Directory directory;
  WorldStore(this.directory);
  static Future<WorldStore> open() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory('${root.path}/pocket_universe_v1');
    await dir.create(recursive: true);
    return WorldStore(dir);
  }
  File _file(String id) {
    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(id)) throw const FormatException('Invalid file ID');
    return File('${directory.path}/$id.json');
  }
  Future<void> write(String id, String data) async {
    final target = _file(id);
    final temp = File('${target.path}.${const Uuid().v4()}.tmp');
    try { await temp.writeAsString(data, flush: true); await temp.rename(target.path); }
    finally { if (await temp.exists()) await temp.delete(); }
  }
  Future<String?> read(String id) async {
    final file = _file(id);
    if (!await file.exists()) return null;
    if (await file.length() > 1000000) throw const FormatException('File too large');
    return file.readAsString();
  }
  Future<String> save(WorldSnapshot world, {String? id}) async {
    final key = id ?? const Uuid().v4();
    final data = world.encode();
    WorldSnapshot.decode(data);
    await write(key, data); return key;
  }
  Future<void> delete(String id) async { final f = _file(id); if (await f.exists()) await f.delete(); }
  Future<List<String>> listIds() async {
    final ids = <String>[];
    await for (final entry in directory.list()) {
      final name = entry.uri.pathSegments.last;
      if (entry is File && name.endsWith('.json') && name != 'settings.json' && name != 'autosave.json' && name != 'welcome_seen.json') ids.add(name.substring(0,name.length-5));
    }
    ids.sort(); return ids;
  }
  Future<void> saveSettings(Map<String,dynamic> settings) => write('settings', jsonEncode(settings));
  Future<Map<String,dynamic>> settings() async {
    final data = await read('settings');
    return data == null ? {} : Map<String,dynamic>.from(jsonDecode(data) as Map);
  }
}
