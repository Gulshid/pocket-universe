import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/celestial_body.dart';
import '../../domain/entities/body_template.dart';
import '../../domain/entities/body_validation.dart';
import '../../domain/enums/celestial_body_type.dart';
import '../providers/camera_provider.dart';
import '../providers/selection_provider.dart';
import '../providers/simulation_provider.dart';
import '../providers/universe_provider.dart';
import 'body_editor.dart';

class WorldBuilder {
  static void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  static Future<void> edit(BuildContext context, WidgetRef ref,
      {CelestialBody? existing, Offset? position}) async {
    final bodies = ref.read(universeProvider);
    if (existing == null && bodies.length >= BodyValidation.maxBodies) {
      _message(context, 'Maximum 64 bodies per universe.');
      return;
    }
    ref.read(simulationProvider.notifier).pause();
    final camera = ref.read(cameraProvider);
    final center = Offset.zero - camera.offset / camera.zoom;
    var initial = existing ?? BodyTemplate.create(CelestialBodyType.planet,
      'body_${DateTime.now().microsecondsSinceEpoch}',
      x: (position ?? center).dx, y: (position ?? center).dy);
    if (existing == null && position == null) {
      while (BodyValidation.overlaps(initial, bodies)) {
        initial = initial.copyWith(x: initial.x + 50);
      }
    }
    final result = await showModalBottomSheet<CelestialBody>(context: context,
      isScrollControlled: true, useSafeArea: true,
      builder: (_) => BodyEditor(initial: initial, others: bodies, editing: existing != null));
    if (!context.mounted || result == null) return;
    final notifier = ref.read(universeProvider.notifier);
    if (existing == null) {
      notifier.addBody(result);
    } else {
      notifier.updateBody(result);
      ref.read(simulationProvider.notifier).invalidateTrail(result.id);
    }
    ref.read(selectionProvider.notifier).selectBody(result.id);
    ref.read(cameraProvider.notifier).focusOnBody(x: result.x, y: result.y);
    _message(context, existing == null ? 'Body added. Press Play to simulate.' : 'Body updated.');
  }

  static Future<bool> _confirm(BuildContext context, String title, String message) async {
    return await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
      title: Text(title), content: Text(message), actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Confirm')),
      ])) ?? false;
  }

  static Future<void> remove(BuildContext context, WidgetRef ref, CelestialBody body) async {
    ref.read(simulationProvider.notifier).pause();
    final yes = await _confirm(context, 'Delete ${body.name}?', 'This removes the body and its orbital trail.');
    if (!context.mounted || !yes) return;
    ref.read(universeProvider.notifier).removeBody(body.id);
    ref.read(simulationProvider.notifier).invalidateTrail(body.id);
    if (ref.read(selectionProvider) == body.id) {
      ref.read(selectionProvider.notifier).clearSelection();
    }
  }

  static Future<void> clear(BuildContext context, WidgetRef ref) async {
    ref.read(simulationProvider.notifier).pause();
    final yes = await _confirm(context, 'Create an empty universe?',
      'All current bodies and trails will be removed. Save your world first if you want to keep it.');
    if (!context.mounted || !yes) return;
    ref.read(simulationProvider.notifier).clearWorld();
  }

  static Future<void> reset(BuildContext context, WidgetRef ref) async {
    ref.read(simulationProvider.notifier).pause();
    final yes = await _confirm(context, 'Restore sample universe?',
      'Your current custom universe will be replaced by the original Sun, Earth and Moon.');
    if (!context.mounted || !yes) return;
    ref.read(simulationProvider.notifier).reset();
  }

  static Future<void> browse(BuildContext context, WidgetRef ref) async {
    ref.read(simulationProvider.notifier).pause();
    final bodies = ref.read(universeProvider);
    final id = await showModalBottomSheet<String>(context: context, useSafeArea: true,
      builder: (sheetContext) => SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.all(16), child: Text('Celestial bodies (${bodies.length})',
          style: Theme.of(sheetContext).textTheme.titleLarge)),
        Expanded(child: bodies.isEmpty ? const Center(child: Text('No bodies yet. Add one to begin.')) :
          ListView.builder(itemCount: bodies.length, itemBuilder: (_, index) {
            final b = bodies[index];
            return ListTile(leading: CircleAvatar(backgroundColor: Color(b.colorValue), radius: 12),
              title: Text(b.name), subtitle: Text(b.type.name), trailing: const Icon(Icons.center_focus_strong),
              onTap: () => Navigator.pop(sheetContext, b.id));
          })),
      ])));
    if (!context.mounted || id == null) return;
    for (final b in ref.read(universeProvider)) {
      if (b.id != id) continue;
      ref.read(selectionProvider.notifier).selectBody(id);
      ref.read(cameraProvider.notifier).focusOnBody(x: b.x, y: b.y);
      break;
    }
  }
}
