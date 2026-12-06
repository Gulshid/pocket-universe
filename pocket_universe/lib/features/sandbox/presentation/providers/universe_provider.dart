import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/sample_universe.dart';
import '../../domain/entities/celestial_body.dart';

final universeProvider =
    NotifierProvider<UniverseNotifier, List<CelestialBody>>(
  UniverseNotifier.new,
);

class UniverseNotifier extends Notifier<List<CelestialBody>> {
  @override
  List<CelestialBody> build() {
    return SampleUniverse.bodies;
  }

  void replaceBodies(List<CelestialBody> bodies) {
    state = List.unmodifiable(bodies);
  }

  void addBody(CelestialBody body) {
    state = [...state, body];
  }

  void removeBody(String id) {
    state = state.where((body) => body.id != id).toList();
  }

  void updateBody(CelestialBody updatedBody) {
    state = [
      for (final body in state)
        if (body.id == updatedBody.id)
          updatedBody
        else
          body,
    ];
  }

  void resetUniverse() {
    state = SampleUniverse.bodies;
  }

  void clearUniverse() {
    state = [];
  }
}