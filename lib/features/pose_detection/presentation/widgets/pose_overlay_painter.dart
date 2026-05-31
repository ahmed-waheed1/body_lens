import 'package:body_lens/features/pose_detection/domain/entities/pose_result.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PoseOverlayPainter extends CustomPainter {
  const PoseOverlayPainter({
    required this.poseResult,
    required this.imageSize,
    this.isMirrored = false,
    this.showOverlay = true,
  });

  final PoseResult poseResult;
  final Size imageSize;
  final bool isMirrored;
  final bool showOverlay;

  static const _connections = [
    // Face
    (PoseLandmarkType.leftEar, PoseLandmarkType.leftEye),
    (PoseLandmarkType.leftEye, PoseLandmarkType.nose),
    (PoseLandmarkType.nose, PoseLandmarkType.rightEye),
    (PoseLandmarkType.rightEye, PoseLandmarkType.rightEar),
    // Torso
    (PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder),
    (PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip),
    (PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip),
    (PoseLandmarkType.leftHip, PoseLandmarkType.rightHip),
    // Left arm
    (PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow),
    (PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist),
    // Right arm
    (PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow),
    (PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist),
    // Left leg
    (PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee),
    (PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle),
    // Right leg
    (PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee),
    (PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle),
  ];

  /// Maps a landmark's image-space coordinate to the canvas coordinate system.
  static Offset landmarkToCanvas({
    required double x,
    required double y,
    required Size imageSize,
    required Size canvasSize,
    bool isMirrored = false,
  }) {
    final scaleX = canvasSize.width / imageSize.width;
    final scaleY = canvasSize.height / imageSize.height;
    final scaledX =
        isMirrored ? (imageSize.width - x) * scaleX : x * scaleX;
    return Offset(scaledX, y * scaleY);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (!showOverlay) return;

    final scaleX = size.width / imageSize.width;
    final scaleY = size.height / imageSize.height;

    Offset toOffset(double x, double y) {
      final scaledX = isMirrored
          ? (imageSize.width - x) * scaleX
          : x * scaleX;
      return Offset(scaledX, y * scaleY);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF00E5FF)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (final (typeA, typeB) in _connections) {
      final a = poseResult.get(typeA);
      final b = poseResult.get(typeB);
      if (a != null &&
          b != null &&
          a.likelihood > 0.5 &&
          b.likelihood > 0.5) {
        canvas.drawLine(
          toOffset(a.x, a.y),
          toOffset(b.x, b.y),
          linePaint,
        );
      }
    }

    final dotPaint = Paint()..style = PaintingStyle.fill;

    for (final point in poseResult.landmarks.values) {
      if (point.likelihood < 0.5) continue;
      dotPaint.color = _colorFor(point.type);
      canvas.drawCircle(toOffset(point.x, point.y), 5, dotPaint);
    }
  }

  Color _colorFor(PoseLandmarkType type) {
    final name = type.name.toLowerCase();
    if (name.contains('eye') ||
        name.contains('ear') ||
        name == 'nose' ||
        name.contains('mouth')) {
      return const Color(0xFFFFEB3B);
    }
    if (name.contains('shoulder') ||
        name.contains('elbow') ||
        name.contains('wrist') ||
        name.contains('pinky') ||
        name.contains('index') ||
        name.contains('thumb')) {
      return const Color(0xFF64B5F6);
    }
    return const Color(0xFF81C784);
  }

  @override
  bool shouldRepaint(PoseOverlayPainter old) =>
      old.poseResult != poseResult ||
      old.imageSize != imageSize ||
      old.isMirrored != isMirrored ||
      old.showOverlay != showOverlay;
}
