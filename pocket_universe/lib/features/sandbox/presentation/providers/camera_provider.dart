import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CameraState {
  final Offset offset;
  final double zoom;

  const CameraState({
    this.offset = Offset.zero,
    this.zoom = 0.55,
  });

  CameraState copyWith({
    Offset? offset,
    double? zoom,
  }) {
    return CameraState(
      offset: offset ?? this.offset,
      zoom: zoom ?? this.zoom,
    );
  }
}

final cameraProvider =
    NotifierProvider<CameraNotifier, CameraState>(
  CameraNotifier.new,
);

class CameraNotifier extends Notifier<CameraState> {
  static const double minZoom = 0.2;
  static const double maxZoom = 5.0;

  @override
  CameraState build() {
    return const CameraState();
  }

  void pan(Offset delta) {
    state = state.copyWith(
      offset: state.offset + delta,
    );
  }

  void focusOnBody({
  required double x,
  required double y,
}) {
  state = state.copyWith(
    offset: Offset(
      -x * state.zoom,
      -y * state.zoom,
    ),
  );
}

  void setCamera({
    required Offset offset,
    required double zoom,
  }) {
    state = CameraState(
      offset: offset,
      zoom: zoom.clamp(minZoom, maxZoom).toDouble(),
    );
  }

  void zoomIn() {
    setZoom(state.zoom * 1.2);
  }

  void zoomOut() {
    setZoom(state.zoom / 1.2);
  }

  void setZoom(double zoom) {
    final newZoom =
        zoom.clamp(minZoom, maxZoom).toDouble();

    state = state.copyWith(
      zoom: newZoom,
      offset: state.offset * (newZoom / state.zoom),
    );
  }

  void resetCamera() {
    state = const CameraState();
  }
}