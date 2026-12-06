import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/selection_provider.dart';
import '../providers/camera_provider.dart';
import 'world_builder.dart';

class BodyInfoPanel extends ConsumerWidget {
  const BodyInfoPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = ref.watch(selectedBodyProvider);

    if (body == null) {
      return const SizedBox.shrink();
    }

    final speed = sqrt(
      body.velocityX * body.velocityX +
          body.velocityY * body.velocityY,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141E32),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white12,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Color.lerp(
                        Color(body.colorValue),
                        Colors.white,
                        0.4,
                      )!,
                      Color(body.colorValue),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      body.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      body.type.name.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF22D3EE),
                        fontSize: 11,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                tooltip: 'Close selection',
                onPressed: () {
                  ref
                      .read(selectionProvider.notifier)
                      .clearSelection();
                },
                icon: const Icon(
                  Icons.close,
                  color: Colors.white70,
                ),
              ),
            ],
          ),

          const Divider(
            color: Colors.white12,
            height: 24,
          ),

          Row(
            children: [
              _infoItem(
                'Mass (u)',
                body.mass.toStringAsFixed(1),
              ),
              _infoItem(
                'Radius (u)',
                body.radius.toStringAsFixed(1),
              ),
              _infoItem(
                'Speed (u/s)',
                speed.toStringAsFixed(2),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              _infoItem(
                'Position X',
                body.x.toStringAsFixed(1),
              ),
              _infoItem(
                'Position Y',
                body.y.toStringAsFixed(1),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [
            OutlinedButton.icon(onPressed: () => WorldBuilder.edit(context, ref, existing: body),
              icon: const Icon(Icons.edit), label: const Text('Edit')),
            OutlinedButton.icon(onPressed: () => WorldBuilder.remove(context, ref, body),
              icon: const Icon(Icons.delete_outline), label: const Text('Delete')),
          ]),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor:
                    const Color(0xFF6366F1),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                ref
                    .read(cameraProvider.notifier)
                    .focusOnBody(
                      x: body.x,
                      y: body.y,
                    );
              },
              icon: const Icon(
                Icons.center_focus_strong,
              ),
              label: const Text('Focus on Body'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}