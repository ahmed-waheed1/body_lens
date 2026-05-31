import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:body_lens/features/pose_detection/domain/entities/landmark_point.dart';
import 'package:body_lens/features/pose_detection/domain/entities/pose_result.dart';
import 'package:camera/camera.dart';
import 'package:flutter/painting.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

abstract interface class PoseDetectorDataSource {
  Future<PoseResult?> detectFromFile(File image);
  Future<PoseResult?> detectFromCameraImage(
    CameraImage image,
    InputImageRotation rotation,
  );
  Future<void> close();
}

final class PoseDetectorDataSourceImpl implements PoseDetectorDataSource {
  PoseDetectorDataSourceImpl()
      : _staticDetector = PoseDetector(
          options: PoseDetectorOptions(
            mode: PoseDetectionMode.single,
            model: PoseDetectionModel.accurate,
          ),
        ),
        _streamDetector = PoseDetector(
          options: PoseDetectorOptions(
            mode: PoseDetectionMode.stream,
            model: PoseDetectionModel.base,
          ),
        );

  final PoseDetector _staticDetector;
  final PoseDetector _streamDetector;

  @override
  Future<PoseResult?> detectFromFile(File image) async {
    final inputImage = InputImage.fromFile(image);

    final results = await Future.wait([
      _staticDetector.processImage(inputImage),
      _getImageSize(image),
    ]);

    final poses = results[0] as List<Pose>;
    final imageSize = results[1] as Size;

    if (poses.isEmpty) return null;
    return _mapPose(poses.first, imageSize);
  }

  @override
  Future<PoseResult?> detectFromCameraImage(
    CameraImage image,
    InputImageRotation rotation,
  ) async {
    final inputImage = _toInputImage(image, rotation);
    if (inputImage == null) return null;

    final poses = await _streamDetector.processImage(inputImage);
    if (poses.isEmpty) return null;

    // Camera images are in landscape; swap for portrait display.
    final displaySize = Size(
      image.height.toDouble(),
      image.width.toDouble(),
    );
    return _mapPose(poses.first, displaySize);
  }

  PoseResult _mapPose(Pose pose, Size imageSize) {
    final landmarks = <PoseLandmarkType, LandmarkPoint>{};
    for (final entry in pose.landmarks.entries) {
      final l = entry.value;
      landmarks[entry.key] = LandmarkPoint(
        type: l.type,
        x: l.x,
        y: l.y,
        z: l.z,
        likelihood: l.likelihood,
      );
    }
    return PoseResult(
      landmarks: landmarks,
      imageWidth: imageSize.width,
      imageHeight: imageSize.height,
    );
  }

  InputImage? _toInputImage(CameraImage image, InputImageRotation rotation) {
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    final Uint8List bytes;
    if (image.planes.length == 1) {
      bytes = image.planes.first.bytes;
    } else {
      final builder = BytesBuilder(copy: false);
      for (final plane in image.planes) {
        builder.add(plane.bytes);
      }
      bytes = builder.toBytes();
    }

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Future<Size> _getImageSize(File file) async {
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final size = Size(
      frame.image.width.toDouble(),
      frame.image.height.toDouble(),
    );
    frame.image.dispose();
    codec.dispose();
    return size;
  }

  @override
  Future<void> close() async {
    await _staticDetector.close();
    await _streamDetector.close();
  }
}
