import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/celestial_body.dart';
import 'universe_provider.dart';

final selectionProvider =
    NotifierProvider<SelectionNotifier, String?>(
  SelectionNotifier.new,
);

class SelectionNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void selectBody(String id) {
    state = id;
  }

  void clearSelection() {
    state = null;
  }
}

final selectedBodyProvider = Provider<CelestialBody?>((ref) {
  final selectedId = ref.watch(selectionProvider);
  final bodies = ref.watch(universeProvider);

  for (final body in bodies) {
    if (body.id == selectedId) {
      return body;
    }
  }

  return null;
});