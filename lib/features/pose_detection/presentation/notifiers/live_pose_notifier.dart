import 'dart:io';

import 'package:body_lens/features/pose_detection/domain/entities/body_measurements.dart';
import 'package:body_lens/features/pose_detection/domain/entities/pose_result.dart';
import 'package:body_lens/features/pose_detection/presentation/providers/pose_providers.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

@immutable
class LivePoseState {
  const LivePoseState({
    this.poseResult,
    this.measurements,
    this.isInitialized = false,
    this.errorMessage,
  });

  final PoseResult? poseResult;
  final BodyMeasurements? measurements;
  final bool isInitialized;
  final String? errorMessage;

  LivePoseState copyWith({
    PoseResult? poseResult,
    BodyMeasurements? measurements,
    bool? isInitialized,
    String? errorMessage,
  }) =>
      LivePoseState(
        poseResult: poseResult ?? this.poseResult,
        measurements: measurements ?? this.measurements,
        isInitialized: isInitialized ?? this.isInitialized,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}

final livePoseNotifierProvider =
    NotifierProvider<LivePoseNotifier, LivePoseState>(
  LivePoseNotifier.new,
);

final class LivePoseNotifier extends Notifier<LivePoseState> {
  CameraController? _controller;
  CameraController? get controller => _controller;

  bool _isProcessing = false;
  DateTime? _lastProcessed;

  @override
  LivePoseState build() {
    ref.onDispose(_disposeCamera);
    return const LivePoseState();
  }

  Future<void> initialize() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        state = state.copyWith(errorMessage: 'No cameras found on this device');
        return;
      }

      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      await _controller!.initialize();
      state = state.copyWith(isInitialized: true);

      final rotation =
          InputImageRotationValue.fromRawValue(camera.sensorOrientation) ??
              InputImageRotation.rotation0deg;

      await _controller!.startImageStream(
        (image) => _onFrame(image, rotation),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> _onFrame(CameraImage image, InputImageRotation rotation) async {
    if (_isProcessing) return;
    final now = DateTime.now();
    if (_lastProcessed != null &&
        now.difference(_lastProcessed!) < const Duration(milliseconds: 150)) {
      return;
    }

    _isProcessing = true;
    _lastProcessed = now;

    try {
      final dataSource = ref.read(poseDetectorDataSourceProvider);
      final poseResult =
          await dataSource.detectFromCameraImage(image, rotation);
      if (poseResult != null) {
        final measurements =
            ref.read(calculateMeasurementsUseCaseProvider)(poseResult);
        state = state.copyWith(
          poseResult: poseResult,
          measurements: measurements,
        );
      }
    } finally {
      _isProcessing = false;
    }
  }

  Future<void> _disposeCamera() async {
    try {
      await _controller?.stopImageStream();
    } catch (_) {}
    await _controller?.dispose();
    _controller = null;
  }
}
