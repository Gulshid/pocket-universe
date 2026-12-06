import '../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../domain/experiment.dart';
import '../../sandbox/presentation/providers/simulation_provider.dart';

class ExperimentsScreen extends ConsumerWidget {
  const ExperimentsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Experiments')),
    body: ListView.builder(padding: const EdgeInsets.all(16), itemCount: Experiments.all.length, itemBuilder: (context, i) {
      final e = Experiments.all[i];
      return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Icon(Icons.science_outlined, color: AppTheme.secondary), const SizedBox(width: 12), Expanded(child: Text(e.title, style: Theme.of(context).textTheme.titleLarge))]),
        const SizedBox(height: 8), Text(e.description), const SizedBox(height: 8), Text(e.observation, style: const TextStyle(color: AppTheme.textSecondary)),
        const SizedBox(height: 12), Align(alignment: Alignment.centerRight, child: FilledButton.icon(icon: const Icon(Icons.play_arrow), label: const Text('Load experiment'), onPressed: () async {
          final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: Text('Load ${e.title}?'), content: const Text('This replaces the current in-memory world.'), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Load'))]));
          if (!context.mounted || ok != true) return;
          ref.read(simulationProvider.notifier).loadWorld(e.bodies, zoom: e.zoom, title: e.title);
          context.pushReplacement('/sandbox');
        }))
      ])));
    }));
}
