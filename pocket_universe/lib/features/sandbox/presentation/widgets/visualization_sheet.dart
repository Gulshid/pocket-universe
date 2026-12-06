import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/visualization_provider.dart';

class VisualizationSheet extends ConsumerWidget {
  const VisualizationSheet({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = ref.watch(visualizationProvider);
    final n = ref.read(visualizationProvider.notifier);
    return SafeArea(child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Padding(padding: EdgeInsets.all(16), child: Text('Visualization', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
      SwitchListTile(title: const Text('Body labels'), value: v.labels, onChanged: (b) => n.update(v.copyWith(labels:b))),
      SwitchListTile(title: const Text('Velocity vectors'), subtitle: const Text('Cyan arrows · direction and relative speed'), value: v.velocity, onChanged: (b) => n.update(v.copyWith(velocity:b))),
      SwitchListTile(title: const Text('Gravity vectors'), subtitle: const Text('Amber arrows · net acceleration'), value: v.gravity, onChanged: (b) => n.update(v.copyWith(gravity:b))),
      SwitchListTile(title: const Text('Coordinate grid'), value: v.grid, onChanged: (b) => n.update(v.copyWith(grid:b))),
      SwitchListTile(title: const Text('Detailed graphics'), value: v.detailed, onChanged: (b) => n.update(v.copyWith(detailed:b))),
      TextButton(onPressed: () => n.update(const VisualizationState()), child: const Text('Restore defaults')),
    ])));
  }
}
