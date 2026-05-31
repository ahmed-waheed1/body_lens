import 'package:body_lens/features/pose_detection/domain/entities/landmark_point.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

@immutable
class PoseResult {
  const PoseResult({
    required this.landmarks,
    required this.imageWidth,
    required this.imageHeight,
  });

  final Map<PoseLandmarkType, LandmarkPoint> landmarks;
  final double imageWidth;
  final double imageHeight;

  LandmarkPoint? get(PoseLandmarkType type) => landmarks[type];
}
