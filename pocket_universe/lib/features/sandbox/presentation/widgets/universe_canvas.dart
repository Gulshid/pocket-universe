import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../painters/space_background_painter.dart';
import '../painters/universe_painter.dart';
import '../providers/universe_provider.dart';
import '../providers/camera_provider.dart';

class UniverseCanvas extends ConsumerStatefulWidget {
  const UniverseCanvas({super.key});

  @override
  ConsumerState<UniverseCanvas> createState() =>
      _UniverseCanvasState();
}

class _UniverseCanvasState
    extends ConsumerState<UniverseCanvas> {
  double _initialZoom = 1.0;
  Offset _worldFocalPoint = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final bodies = ref.watch(universeProvider);
    final camera = ref.watch(cameraProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final center = Offset(
          constraints.maxWidth / 2,
          constraints.maxHeight / 2,
        );

        return GestureDetector(
          behavior: HitTestBehavior.opaque,

          onScaleStart: (details) {
            final current = ref.read(cameraProvider);

            _initialZoom = current.zoom;

            _worldFocalPoint =
                (details.localFocalPoint -
                        center -
                        current.offset) /
                    current.zoom;
          },

          onScaleUpdate: (details) {
            final zoom = (_initialZoom * details.scale)
                .clamp(
                  CameraNotifier.minZoom,
                  CameraNotifier.maxZoom,
                )
                .toDouble();

            final offset = details.localFocalPoint -
                center -
                (_worldFocalPoint * zoom);

            ref.read(cameraProvider.notifier).setCamera(
                  offset: offset,
                  zoom: zoom,
                );
          },

          child: SizedBox.expand(
            child: CustomPaint(
              painter: SpaceBackgroundPainter(),
              foregroundPainter: UniversePainter(
                bodies: bodies,
                camera: camera,
              ),
            ),
          ),
        );
      },
    );
  }
}