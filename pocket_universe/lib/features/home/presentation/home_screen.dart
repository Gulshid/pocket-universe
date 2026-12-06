import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/universe_brand.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../sandbox/presentation/providers/simulation_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
      Container(height: 240, decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: const RadialGradient(colors: [AppTheme.heroGlow, AppTheme.heroMid, AppTheme.background])), child: const Center(child: UniverseBrand(size: 210))),
      const SizedBox(height: 24),
      Text('PocketUniverse', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('Create. Simulate. Explore.', style: TextStyle(color: AppTheme.secondary, fontSize: 18)),
      const SizedBox(height: 24),
      FilledButton.icon(onPressed: () => context.push('/sandbox'), icon: const Icon(Icons.play_arrow), label: const Text('Open sandbox')),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: () => context.push('/experiments'), icon: const Icon(Icons.science_outlined), label: const Text('Explore experiments')),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: () async {
        final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Start an empty universe?'), content: const Text('This replaces your current in-memory world.'), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Create'))]));
        if (!context.mounted || ok != true) return;
        ref.read(simulationProvider.notifier).clearWorld();
        context.push('/sandbox');
      }, icon: const Icon(Icons.add), label: const Text('New empty universe')),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: () => context.push('/saved'), icon: const Icon(Icons.folder_open), label: const Text('Saved worlds')),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: () => context.push('/settings'), icon: const Icon(Icons.settings), label: const Text('Settings')),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: () => context.push('/guide'), icon: const Icon(Icons.menu_book), label: const Text('User guide')),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: () => context.push('/about'), icon: const Icon(Icons.info_outline), label: const Text('About PocketUniverse')),
      const SizedBox(height: 24),
      const Text('Offline Newtonian physics sandbox • Fictional scaled units • No network required', style: TextStyle(color: AppTheme.textMuted)),
    ])));
  }
}
