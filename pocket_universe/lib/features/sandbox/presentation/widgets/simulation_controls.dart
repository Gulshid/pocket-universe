import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/simulation_provider.dart';


class SimulationControls extends ConsumerWidget {
  const SimulationControls({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(simulationProvider);
    final controller = ref.read(simulationProvider.notifier);
    final speeds = <double>{0.25, 0.5, 1.0, 2.0, 4.0, state.speed}.toList()..sort();
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
            IconButton(tooltip: state.running ? 'Pause' : 'Play',
              onPressed: controller.toggleRunning,
              icon: Icon(state.running ? Icons.pause : Icons.play_arrow)),
            IconButton(tooltip: 'Single physics step',
              onPressed: state.running ? null : controller.stepOnce,
              icon: const Icon(Icons.skip_next)),
            IconButton(tooltip: 'Restart loaded world', onPressed: () async {
              controller.pause();
              final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Restart loaded world?'), content: const Text('Current edits and motion will be discarded.'), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Restart'))]));
              if (context.mounted && ok == true) controller.restartWorld();
            },
              icon: const Icon(Icons.restart_alt)),
            IconButton(tooltip: state.showTrails ? 'Hide trails' : 'Show trails',
              onPressed: controller.toggleTrails,
              icon: Icon(Icons.timeline, color: state.showTrails ? AppTheme.secondary : AppTheme.textMuted)),
            DropdownButton<double>(value: state.speed, isDense: true,
              items: [for (final speed in speeds)
                DropdownMenuItem(value: speed, child: Text('${speed}x'))],
              onChanged: (value) { if (value != null) controller.setSpeed(value); }),
          ]),
          Text('Simulation time: ${state.elapsed.toStringAsFixed(1)} s',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
        ]),
      ),
    );
  }
}
