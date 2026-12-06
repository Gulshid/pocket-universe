import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../painters/space_background_painter.dart';
import '../painters/universe_painter.dart';
import '../providers/universe_provider.dart';

class UniverseCanvas extends ConsumerWidget {
  const UniverseCanvas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bodies = ref.watch(universeProvider);

    return SizedBox.expand(
      child: CustomPaint(
        painter: SpaceBackgroundPainter(),
        foregroundPainter: UniversePainter(
          bodies: bodies,
        ),
      ),
    );
  }
}