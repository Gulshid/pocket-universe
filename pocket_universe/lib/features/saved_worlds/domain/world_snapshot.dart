import 'dart:convert';
import '../../sandbox/domain/entities/celestial_body.dart';
import '../../sandbox/domain/enums/celestial_body_type.dart';

class WorldSnapshot {
  final String name;
  final List<CelestialBody> bodies;
  final double elapsed, zoom, offsetX, offsetY, speed;
  final bool showTrails;
  WorldSnapshot({required this.name, required List<CelestialBody> bodies,
    this.elapsed = 0, this.zoom = .55, this.offsetX = 0, this.offsetY = 0,
    this.speed = 1, this.showTrails = true}) : bodies = List.unmodifiable(bodies);
  WorldSnapshot renamed(String value) => WorldSnapshot(name: value, bodies: bodies,
    elapsed: elapsed, zoom: zoom, offsetX: offsetX, offsetY: offsetY, speed: speed, showTrails: showTrails);
  String encode() => jsonEncode({ 'version': 1, 'name': name, 'elapsed': elapsed,
    'zoom': zoom, 'offsetX': offsetX, 'offsetY': offsetY, 'speed': speed, 'showTrails': showTrails,
    'bodies': bodies.map((b) => {'id': b.id, 'name': b.name, 'type': b.type.name,
      'mass': b.mass, 'radius': b.radius, 'x': b.x, 'y': b.y, 'velocityX': b.velocityX,
      'velocityY': b.velocityY, 'colorValue': b.colorValue}).toList() });
  static WorldSnapshot decode(String source) {
    if (source.length > 1000000) throw const FormatException('World exceeds size limit');
    final data = jsonDecode(source);
    if (data is! Map<String,dynamic> || data['version'] != 1) throw const FormatException('Unsupported world format');
    double number(dynamic v, double min, double max) {
      if (v is! num || !v.isFinite || v < min || v > max) throw const FormatException('Invalid numeric property');
      return v.toDouble();
    }
    String string(dynamic v) {
      if (v is! String || v.trim().isEmpty || v.length > 200) throw const FormatException('Invalid text property');
      return v.trim();
    }
    final raw = data['bodies'];
    if (raw is! List || raw.length > 64) throw const FormatException('Invalid body list');
    final ids = <String>{};
    final bodies = raw.map((b) {
      if (b is! Map<String,dynamic>) throw const FormatException('Invalid body');
      final id = string(b['id']);
      if (!ids.add(id)) throw const FormatException('Duplicate body ID');
      final color = b['colorValue'];
      if (color is! int || color < 0 || color > 0xffffffff) throw const FormatException('Invalid color');
      final types = CelestialBodyType.values.where((t) => t.name == b['type']);
      if (types.isEmpty) throw const FormatException('Unknown body type');
      return CelestialBody(id: id, name: string(b['name']), type: types.first,
        mass: number(b['mass'], 1e-12, 1e12), radius: number(b['radius'], 1e-12, 1e9),
        x: number(b['x'], -1e12, 1e12), y: number(b['y'], -1e12, 1e12),
        velocityX: number(b['velocityX'], -1e9, 1e9), velocityY: number(b['velocityY'], -1e9, 1e9), colorValue: color);
    }).toList();
    if (data['showTrails'] is! bool) throw const FormatException('Invalid trails setting');
    return WorldSnapshot(name: string(data['name']), bodies: bodies,
      elapsed: number(data['elapsed'], 0, 1e15), zoom: number(data['zoom'], .2, 5),
      offsetX: number(data['offsetX'], -1e12, 1e12), offsetY: number(data['offsetY'], -1e12, 1e12),
      speed: number(data['speed'], .25, 4), showTrails: data['showTrails'] as bool);
  }
}
