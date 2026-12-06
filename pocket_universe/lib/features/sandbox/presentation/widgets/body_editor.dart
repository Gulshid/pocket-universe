import 'package:flutter/material.dart';
import '../../domain/entities/celestial_body.dart';
import '../../domain/entities/body_template.dart';
import '../../domain/entities/body_validation.dart';
import '../../domain/enums/celestial_body_type.dart';

class BodyEditor extends StatefulWidget {
  final CelestialBody initial;
  final bool editing;
  final List<CelestialBody> others;
  const BodyEditor({super.key, required this.initial, required this.others,
    required this.editing});
  @override
  State<BodyEditor> createState() => _BodyEditorState();
}

class _BodyEditorState extends State<BodyEditor> {
  final _form = GlobalKey<FormState>();
  late final List<TextEditingController> _fields;
  late CelestialBodyType _type;
  late int _color;
  String? _error;
  static const _palette = [0xFFFFB300, 0xFF2196F3, 0xFFB0BEC5,
    0xFF8D6E63, 0xFF80DEEA, 0xFF9575CD, 0xFFEF5350, 0xFF66BB6A,
    0xFFF06292, 0xFFFFFFFF];
  @override
  void initState() {
    super.initState();
    final b = widget.initial;
    _type = b.type;
    _color = b.colorValue;
    _fields = [b.name, b.mass, b.radius, b.x, b.y, b.velocityX, b.velocityY]
        .map((v) => TextEditingController(text: v.toString())).toList();
  }
  @override
  void dispose() {
    for (final field in _fields) { field.dispose(); }
    super.dispose();
  }
  void _preset(CelestialBodyType type) {
    setState(() {
      _type = type;
      if (!widget.editing) {
        final b = BodyTemplate.create(type, widget.initial.id);
        _fields[0].text = b.name;
        _fields[1].text = b.mass.toString();
        _fields[2].text = b.radius.toString();
        _color = b.colorValue;
      }
      _error = null;
    });
  }
  void _save() {
    if (!_form.currentState!.validate()) return;
    double n(int i) => double.parse(_fields[i].text.trim());
    final b = widget.initial.copyWith(name: _fields[0].text.trim(), type: _type,
      mass: n(1), radius: n(2), x: n(3), y: n(4), velocityX: n(5),
      velocityY: n(6), colorValue: _color);
    if (BodyValidation.overlaps(b, widget.others)) {
      setState(() => _error = 'Bodies overlap. Change position or radius before saving.');
      return;
    }
    Navigator.of(context).pop(b);
  }
  Widget _number(int i, String label, double min, double max) => TextFormField(
    controller: _fields[i], decoration: InputDecoration(labelText: label,
      border: const OutlineInputBorder()),
    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
    validator: (v) => BodyValidation.number(v, min, max),
  );
  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Form(
        key: _form, child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.editing ? 'Edit celestial body' : 'Create celestial body',
            style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          const Text('All values use fictional sandbox units. Simulation is paused while editing.'),
          const SizedBox(height: 16),
          DropdownButtonFormField<CelestialBodyType>(value: _type,
            decoration: const InputDecoration(labelText: 'Body type', border: OutlineInputBorder()),
            items: [for (final type in CelestialBodyType.values)
              DropdownMenuItem(value: type, child: Text(type == CelestialBodyType.blackHole ? 'Black hole' : type.name))],
            onChanged: (type) { if (type != null) _preset(type); }),
          const SizedBox(height: 12),
          TextFormField(controller: _fields[0], maxLength: 40,
            decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
            validator: (v) => (v == null || v.trim().isEmpty || v.trim().length > 40) ? 'Enter a name (1–40 characters)' : null),
          const SizedBox(height: 8),
          _number(1, 'Mass (u)', 0.001, 100000), const SizedBox(height: 12),
          _number(2, 'Radius (u)', 1, 200), const SizedBox(height: 12),
          _number(3, 'Position X (u)', -100000, 100000), const SizedBox(height: 12),
          _number(4, 'Position Y (u)', -100000, 100000), const SizedBox(height: 12),
          _number(5, 'Velocity X (u/s)', -500, 500), const SizedBox(height: 12),
          _number(6, 'Velocity Y (u/s)', -500, 500), const SizedBox(height: 16),
          const Text('Body color'), const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final color in {..._palette, _color})
            Semantics(button: true, selected: color == _color,
              label: 'Color ${color.toRadixString(16)}', child: InkWell(
              onTap: () => setState(() => _color = color), borderRadius: BorderRadius.circular(24),
              child: Container(width: 44, height: 44, decoration: BoxDecoration(
                color: Color(color), shape: BoxShape.circle,
                border: Border.all(color: color == _color ? Colors.white : Colors.transparent, width: 3)),
                child: color == _color ? const Icon(Icons.check, color: Colors.black) : null))) ]),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 12),
            child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: Text(widget.editing ? 'Save changes' : 'Add to universe')),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ]),
      )),
    ));
  }
}
