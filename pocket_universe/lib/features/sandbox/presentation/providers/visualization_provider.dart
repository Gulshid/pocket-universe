import 'package:flutter_riverpod/flutter_riverpod.dart';

class VisualizationState {
  final bool labels, velocity, gravity, grid, detailed;
  const VisualizationState({this.labels = true, this.velocity = false, this.gravity = false, this.grid = false, this.detailed = true});
  VisualizationState copyWith({bool? labels, bool? velocity, bool? gravity, bool? grid, bool? detailed}) => VisualizationState(
    labels: labels ?? this.labels, velocity: velocity ?? this.velocity,
    gravity: gravity ?? this.gravity, grid: grid ?? this.grid, detailed: detailed ?? this.detailed);
}
final visualizationProvider = NotifierProvider<VisualizationNotifier, VisualizationState>(VisualizationNotifier.new);
class VisualizationNotifier extends Notifier<VisualizationState> {
  @override
  VisualizationState build() => const VisualizationState();
  void update(VisualizationState value) => state = value;
}
