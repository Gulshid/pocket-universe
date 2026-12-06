import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../painters/space_background_painter.dart';
import '../painters/universe_painter.dart';
import '../providers/universe_provider.dart';
import '../providers/camera_provider.dart';
import '../providers/selection_provider.dart';
import '../providers/simulation_provider.dart';
import 'world_builder.dart';
import '../providers/visualization_provider.dart';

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
    final selectedId = ref.watch(selectionProvider);
    final simulation = ref.watch(simulationProvider);
    final visualization = ref.watch(visualizationProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final center = Offset(
          constraints.maxWidth / 2,
          constraints.maxHeight / 2,
        );

        return GestureDetector(
          behavior: HitTestBehavior.opaque,

          onLongPressStart: (details) {
            final current = ref.read(cameraProvider);
            final position = (details.localPosition - center - current.offset) / current.zoom;
            WorldBuilder.edit(context, ref, position: position);
          },
          // Body selection
          onTapUp: (details) {
            _handleBodySelection(
              details.localPosition,
              center,
            );
          },

          // Camera gesture start
          onScaleStart: (details) {
            final current = ref.read(cameraProvider);

            _initialZoom = current.zoom;

            _worldFocalPoint =
                (details.localFocalPoint -
                        center -
                        current.offset) /
                    current.zoom;
          },

          // Camera gesture update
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
            child: ClipRect(
              child: Stack(fit: StackFit.expand, children: [
                RepaintBoundary(child: CustomPaint(painter: SpaceBackgroundPainter())),
                RepaintBoundary(child: CustomPaint(
                painter: UniversePainter(
                  bodies: bodies,
                  visualization: visualization,
                  camera: camera,
                  selectedBodyId: selectedId,
                  trails: simulation.showTrails ? simulation.trails : const {},
                ),
              )),
              ]),
            ),
          ),
        );
      },
    );
  }

  void _handleBodySelection(
    Offset touchPosition,
    Offset center,
  ) {
    final camera = ref.read(cameraProvider);
    final bodies = ref.read(universeProvider);
    final selection =
        ref.read(selectionProvider.notifier);

    final worldPosition =
        (touchPosition - center - camera.offset) /
            camera.zoom;

    String? nearestBodyId;
    double nearestDistance = double.infinity;

    for (final body in bodies) {
      final bodyPosition = Offset(body.x, body.y);

      final distance =
          (worldPosition - bodyPosition).distance;

      final hitRadius = math.max(
        body.radius,
        22.0 / camera.zoom,
      );

      if (distance <= hitRadius &&
          distance < nearestDistance) {
        nearestDistance = distance;
        nearestBodyId = body.id;
      }
    }

    if (nearestBodyId != null) {
      selection.selectBody(nearestBodyId);
    } else {
      selection.clearSelection();
    }
  }
}