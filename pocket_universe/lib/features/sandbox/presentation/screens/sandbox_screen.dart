import '../../../../core/theme/app_theme.dart';
import 'dart:async';
import '../../../saved_worlds/presentation/persistence_provider.dart';
import '../../../saved_worlds/presentation/saved_worlds_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/visualization_sheet.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/selection_provider.dart';
import '../providers/simulation_provider.dart';
import '../widgets/universe_canvas.dart';
import '../widgets/camera_controls.dart';
import '../widgets/body_info_panel.dart';
import '../widgets/simulation_controls.dart';
import '../widgets/world_builder.dart';
import '../providers/universe_provider.dart';

class SandboxScreen extends ConsumerStatefulWidget {
  const SandboxScreen({super.key});
  @override
  ConsumerState<SandboxScreen> createState() => _SandboxScreenState();
}

class _SandboxScreenState extends ConsumerState<SandboxScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  Duration? _previous;
  Timer? _autosaveTimer;
  Future<void> _saveSession() async {
    try { await ref.read(persistenceProvider).autosave(); }
    catch (e) { if (mounted) storageMessage(context, 'Autosave failed: $e'); }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_onTick)..start();
    _autosaveTimer = Timer.periodic(const Duration(seconds: 15), (_) { if (mounted && _ticker.isActive && ModalRoute.of(context)?.isCurrent == true) unawaited(_saveSession()); });
  }
  void _onTick(Duration elapsed) {
    if (ModalRoute.of(context)?.isCurrent != true) { _previous = null; return; }
    final previous = _previous;
    _previous = elapsed;
    if (previous == null) return;
    final seconds = (elapsed - previous).inMicroseconds / 1000000;
    ref.read(simulationProvider.notifier).advance(seconds);
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _previous = null;
      if (!_ticker.isActive) _ticker.start();
    } else {
      unawaited(_saveSession());
      _ticker.stop();
      _previous = null;
    }
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autosaveTimer?.cancel();
    _ticker.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final hasSelection = ref.watch(selectedBodyProvider.select((body) => body != null));
    return PopScope(
      onPopInvokedWithResult: (didPop, result) { if (didPop) unawaited(_saveSession()); },
      child: Scaffold(
      appBar: AppBar(title: const Text('Universe Sandbox'), leading: IconButton(icon: const Icon(Icons.home_outlined), tooltip: 'Home', onPressed: () async { ref.read(simulationProvider.notifier).pause(); await _saveSession(); if (context.mounted) context.go('/'); }), actions: [
        IconButton(icon: const Icon(Icons.save_outlined), tooltip: 'Save universe', onPressed: () { ref.read(simulationProvider.notifier).pause(); unawaited(saveCurrentWorld(context, ref)); }),
        IconButton(icon: const Icon(Icons.tune), tooltip: 'Visualization', onPressed: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => const VisualizationSheet())),
        IconButton(tooltip: 'Add body', icon: const Icon(Icons.add_circle_outline),
          onPressed: () => WorldBuilder.edit(context, ref)),
        PopupMenuButton<String>(onSelected: (value) {
          if (value == 'saved') { ref.read(simulationProvider.notifier).pause(); context.push('/saved'); }
          if (value == 'experiments') { ref.read(simulationProvider.notifier).pause(); context.push('/experiments'); }
          if (value == 'guide') { ref.read(simulationProvider.notifier).pause(); context.push('/guide'); }
          if (value == 'restart') {
            final controller = ref.read(simulationProvider.notifier);
            controller.pause();
            showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Restart loaded world?'), content: const Text('Current edits and motion will be discarded.'), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Restart'))])).then((ok) { if (mounted && ok == true) controller.restartWorld(); });
          }
          if (value == 'browse') WorldBuilder.browse(context, ref);
          if (value == 'clear') WorldBuilder.clear(context, ref);
          if (value == 'reset') WorldBuilder.reset(context, ref);
        }, itemBuilder: (_) => const [
          PopupMenuItem(value: 'guide', child: Text('User guide')),
          PopupMenuItem(value: 'saved', child: Text('Saved worlds')),
          PopupMenuItem(value: 'experiments', child: Text('Experiments')),
          PopupMenuItem(value: 'restart', child: Text('Restart loaded preset')),
          PopupMenuItem(value: 'browse', child: Text('Body list')),
          PopupMenuItem(value: 'clear', child: Text('New empty universe')),
          PopupMenuItem(value: 'reset', child: Text('Restore sample universe')),
        ]),
      ]),
      body: SafeArea(top: false, child: Column(children: [
        Expanded(child: Stack(children: [
          const Positioned.fill(child: UniverseCanvas()),
          Positioned(left: 12, top: 12, child: Material(
            color: AppTheme.surface, borderRadius: BorderRadius.circular(8),
            child: Padding(padding: const EdgeInsets.all(8), child: Text(
              '${ref.watch(universeProvider.select((b) => b.length))} bodies · Long press to add',
              style: const TextStyle(fontSize: 11)))),
          ),
          const Positioned(right: 12, bottom: 12, child: CameraControls()),
        ])),
        if (hasSelection)
          const Flexible(flex: 1, child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(12, 4, 12, 4), child: BodyInfoPanel())),
        const Padding(padding: EdgeInsets.fromLTRB(12, 4, 12, 8), child: SimulationControls()),
      ])),
    ));
  }
}
