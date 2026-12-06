import '../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../saved_worlds/presentation/persistence_provider.dart';
import '../../../shared/widgets/universe_brand.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});
  static const sections = <(IconData, String, String)>[
    (Icons.touch_app, 'Explore the canvas', 'Drag to pan, pinch to zoom, or use the camera buttons. Tap a body to inspect it; tap empty space to deselect.'),
    (Icons.play_circle_outline, 'Run a simulation', 'Press Play to start gravity. Pause to inspect, use single-step while paused, and adjust the speed. Restart discards edits made since the world was loaded.'),
    (Icons.add_circle_outline, 'Create your universe', 'Use Add body or long-press the canvas. Choose a template, set mass, radius, position and velocity. Select a body to edit, delete or focus it.'),
    (Icons.tune, 'Visualize physics', 'Open visualization settings to toggle labels, velocity arrows, gravity arrows, grid and detailed graphics. Toggle trails from the simulation controls.'),
    (Icons.science_outlined, 'Try experiments', 'Load one of six presets to explore collisions, binary stars, escape velocity and more.'),
    (Icons.save_outlined, 'Keep your worlds', 'Use Save in the sandbox. Saved worlds supports rename, delete, copy JSON and paste JSON import. Recover last session restores the latest autosave when enabled.'),
    (Icons.info_outline, 'Understand the limits', 'This is a two-dimensional Newtonian simulation with scaled fictional units. Collisions merge bodies. Black holes and textures are illustrative, not relativistic or astronomical models.'),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('User guide')), body: ListView(padding: const EdgeInsets.all(16), children: [
    Text('Explore with confidence', style: Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height: 12),
    for (final section in sections) Card(child: ExpansionTile(leading: Icon(section.$1), title: Text(section.$2), children: [Padding(padding: const EdgeInsets.fromLTRB(16,0,16,16), child: Text(section.$3))])),
  ]));
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}
class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _index = 0;
  bool _busy = false;
  final _pages = const [
    ('Your universe awaits', 'Create stars, planets and moons in an interactive space sandbox.', Icons.public),
    ('Make gravity visible', 'Run experiments, watch orbits evolve and explore velocity and gravity vectors.', Icons.science_outlined),
    ('Keep your discoveries', 'Save worlds locally, recover your last session and copy JSON backups. No account required.', Icons.save_outlined),
  ];
  Future<void> _finish() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await (await ref.read(worldStoreProvider.future)).write('welcome_seen', 'true');
      if (mounted) context.go('/');
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save welcome preference. You can still continue.'), duration: Duration(seconds: 3)));
      context.go('/');
    }
  }
  @override
  Widget build(BuildContext context) {
    final page = _pages[_index];
    return Scaffold(body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
      Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _busy ? null : _finish, child: const Text('Skip'))),
      const Center(child: UniverseBrand(size: 200)),
      const SizedBox(height: 24),
      Icon(page.$3, color: AppTheme.secondary, size: 36),
      const SizedBox(height: 16),
      Text(page.$1, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 12),
      Text(page.$2, textAlign: TextAlign.center),
      const SizedBox(height: 32),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (var i=0;i<_pages.length;i++) AnimatedContainer(duration: const Duration(milliseconds: 180), margin: const EdgeInsets.all(4), width: i==_index?24:8, height: 8, decoration: BoxDecoration(color: i==_index?AppTheme.secondary:AppTheme.outline,borderRadius: BorderRadius.circular(8)))]),
      const SizedBox(height: 24),
      FilledButton(onPressed: _busy ? null : () { if (_index == _pages.length-1) { _finish(); } else { setState(() => _index++); } }, child: Text(_index == _pages.length-1 ? 'Start exploring' : 'Next')),
      if (_index>0) TextButton(onPressed: _busy?null:()=>setState(()=>_index--), child: const Text('Back')),
    ])));
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('About')), body: ListView(padding: const EdgeInsets.all(24), children: [
    const Center(child: UniverseBrand()),
    Text('PocketUniverse', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
    const Text('Version 1.0.0 • Local edition', textAlign: TextAlign.center),
    const SizedBox(height: 24),
    const Text('Create. Simulate. Explore. An offline Flutter sandbox powered by a custom Dart gravitational engine.'),
    const SizedBox(height: 12),
    const Text('Educational simulation only. Scaled units, simplified collisions and decorative celestial graphics are not suitable for scientific predictions.'),
    const SizedBox(height: 24),
    ListTile(leading: const Icon(Icons.menu_book), title: const Text('User guide'), onTap: ()=>context.push('/guide')),
    ListTile(leading: const Icon(Icons.privacy_tip_outlined), title: const Text('Privacy'), onTap: ()=>context.push('/privacy')),
    ListTile(leading: const Icon(Icons.description_outlined), title: const Text('Open-source licenses'), onTap: ()=>showLicensePage(context: context, applicationName: 'PocketUniverse', applicationVersion: '1.0.0')),
  ]));
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Privacy')), body: ListView(padding: const EdgeInsets.all(24), children: const [
    Text('Local-first privacy', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), SizedBox(height: 16),
    Text('This edition does not implement accounts, advertising, analytics, or remote data uploads. Your created worlds, settings, welcome preference and autosave are kept in application storage.'), SizedBox(height: 16),
    Text('Import and export use text and the system clipboard. Copied data may be available to other software according to your operating system settings. Only import JSON from sources you trust.'), SizedBox(height: 16),
    Text('Delete individual worlds from Saved Worlds. You can clear the recovery snapshot in Settings and disable future autosaves. Clearing app data or uninstalling may remove local data; device backup behavior depends on your operating system.'), SizedBox(height: 16),
    Text('Keep a separate JSON backup of important worlds. This notice describes the supplied local edition; update it if you add network services or tracking later.'),
  ]));
}
