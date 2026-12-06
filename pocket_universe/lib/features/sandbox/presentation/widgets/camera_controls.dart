import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/camera_provider.dart';

class CameraControls extends ConsumerWidget {
  const CameraControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final camera = ref.watch(cameraProvider);
    final controller = ref.read(cameraProvider.notifier);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _controlButton(
          icon: Icons.add,
          tooltip: 'Zoom in',
          onPressed: controller.zoomIn,
        ),

        const SizedBox(height: 8),

        _controlButton(
          icon: Icons.remove,
          tooltip: 'Zoom out',
          onPressed: controller.zoomOut,
        ),

        const SizedBox(height: 8),

        _controlButton(
          icon: Icons.center_focus_strong,
          tooltip: 'Reset camera',
          onPressed: controller.resetCamera,
        ),

        const SizedBox(height: 12),

        Text(
          '${camera.zoom.toStringAsFixed(1)}x',
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _controlButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.border,
        ),
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: AppTheme.text,
        ),
      ),
    );
  }
}