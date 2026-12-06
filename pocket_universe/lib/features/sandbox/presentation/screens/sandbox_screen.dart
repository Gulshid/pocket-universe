import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/selection_provider.dart';
import '../widgets/universe_canvas.dart';
import '../widgets/camera_controls.dart';
import '../widgets/body_info_panel.dart';

class SandboxScreen extends ConsumerWidget {
  const SandboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedBody = ref.watch(selectedBodyProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF080C19),

      appBar: AppBar(
        backgroundColor: const Color(0xFF080C19),
        foregroundColor: Colors.white,
        title: const Text('Universe Sandbox'),
        centerTitle: true,
      ),

      body: Column(
        children: [
          const Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: UniverseCanvas(),
                ),

                Positioned(
                  right: 16,
                  bottom: 16,
                  child: CameraControls(),
                ),
              ],
            ),
          ),

          if (selectedBody != null)
            const SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  12, 8, 12, 12,
                ),
                child: BodyInfoPanel(),
              ),
            )
          else
            const SafeArea(
              top: false,
              child: SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}