import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/simulation_provider.dart';

class SimulationControls extends ConsumerWidget {
  const SimulationControls({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(simulationProvider);
    final controller = ref.read(simulationProvider.notifier);
    return Material(
      color: const Color(0xFF141E32),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            IconButton(tooltip: state.running ? 'Pause' : 'Play',
              onPressed: controller.toggleRunning,
              icon: Icon(state.running ? Icons.pause : Icons.play_arrow)),
            IconButton(tooltip: 'Single physics step',
              onPressed: state.running ? null : controller.stepOnce,
              icon: const Icon(Icons.skip_next)),
            IconButton(tooltip: 'Reset simulation', onPressed: controller.reset,
              icon: const Icon(Icons.restart_alt)),
            IconButton(tooltip: state.showTrails ? 'Hide trails' : 'Show trails',
              onPressed: controller.toggleTrails,
              icon: Icon(Icons.timeline, color: state.showTrails ? const Color(0xFF22D3EE) : Colors.white54)),
            const Spacer(),
            DropdownButton<double>(value: state.speed, isDense: true,
              items: [for (final speed in [0.25, 0.5, 1.0, 2.0, 4.0])
                DropdownMenuItem(value: speed, child: Text('${speed}x'))],
              onChanged: (value) { if (value != null) controller.setSpeed(value); }),
          ]),
          Text('Simulation time: ${state.elapsed.toStringAsFixed(1)} s',
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ]),
      ),
    );
  }
}
