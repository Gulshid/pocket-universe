import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/selection_provider.dart';
import '../providers/simulation_provider.dart';
import '../widgets/universe_canvas.dart';
import '../widgets/camera_controls.dart';
import '../widgets/body_info_panel.dart';
import '../widgets/simulation_controls.dart';

class SandboxScreen extends ConsumerStatefulWidget {
  const SandboxScreen({super.key});
  @override
  ConsumerState<SandboxScreen> createState() => _SandboxScreenState();
}

class _SandboxScreenState extends ConsumerState<SandboxScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  Duration? _previous;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_onTick)..start();
  }
  void _onTick(Duration elapsed) {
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
      _ticker.stop();
      _previous = null;
    }
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final hasSelection = ref.watch(selectedBodyProvider.select((body) => body != null));
    return Scaffold(
      appBar: AppBar(title: const Text('Universe Sandbox'), centerTitle: true),
      body: SafeArea(top: false, child: Column(children: [
        const Expanded(child: Stack(children: [
          Positioned.fill(child: UniverseCanvas()),
          Positioned(right: 12, bottom: 12, child: CameraControls()),
        ])),
        if (hasSelection)
          const Flexible(flex: 1, child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(12, 4, 12, 4), child: BodyInfoPanel())),
        const Padding(padding: EdgeInsets.fromLTRB(12, 4, 12, 8), child: SimulationControls()),
      ])),
    );
  }
}
