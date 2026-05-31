import 'dart:math' as math;

import 'package:body_lens/features/pose_detection/domain/entities/landmark_point.dart';
import 'package:body_lens/features/pose_detection/domain/entities/pose_result.dart';
import 'package:body_lens/features/pose_detection/domain/entities/symmetry_analysis.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

final class CalculateSymmetryUseCase {
  const CalculateSymmetryUseCase();

  SymmetryAnalysis call(PoseResult pose) {
    LandmarkPoint? p(PoseLandmarkType t) => pose.get(t);

    final lShoulder = p(PoseLandmarkType.leftShoulder);
    final rShoulder = p(PoseLandmarkType.rightShoulder);
    final lHip = p(PoseLandmarkType.leftHip);
    final rHip = p(PoseLandmarkType.rightHip);
    final lElbow = p(PoseLandmarkType.leftElbow);
    final rElbow = p(PoseLandmarkType.rightElbow);
    final lWrist = p(PoseLandmarkType.leftWrist);
    final rWrist = p(PoseLandmarkType.rightWrist);
    final lKnee = p(PoseLandmarkType.leftKnee);
    final rKnee = p(PoseLandmarkType.rightKnee);
    final lAnkle = p(PoseLandmarkType.leftAnkle);
    final rAnkle = p(PoseLandmarkType.rightAnkle);

    final leftArm =
        _dist(lShoulder, lElbow) + _dist(lElbow, lWrist);
    final rightArm =
        _dist(rShoulder, rElbow) + _dist(rElbow, rWrist);
    final leftLeg =
        _dist(lHip, lKnee) + _dist(lKnee, lAnkle);
    final rightLeg =
        _dist(rHip, rKnee) + _dist(rKnee, rAnkle);

    final armDiff = _pctDiff(leftArm, rightArm);
    final legDiff = _pctDiff(leftLeg, rightLeg);

    final shoulderBalance = (lShoulder != null && rShoulder != null)
        ? (100 -
                ((lShoulder.y - rShoulder.y).abs() / pose.imageHeight) *
                    1000)
            .clamp(0.0, 100.0)
        : 100.0;

    final hipBalance = (lHip != null && rHip != null)
        ? (100 -
                ((lHip.y - rHip.y).abs() / pose.imageHeight) * 1000)
            .clamp(0.0, 100.0)
        : 100.0;

    final penalties = [
      armDiff,
      legDiff,
      100 - shoulderBalance,
      100 - hipBalance,
    ];
    final avgPenalty =
        penalties.fold(0.0, (a, b) => a + b) / penalties.length;
    final score = (100 - avgPenalty).clamp(0.0, 100.0);

    return SymmetryAnalysis(
      armLengthDiffPct: armDiff,
      legLengthDiffPct: legDiff,
      shoulderBalance: shoulderBalance,
      hipBalance: hipBalance,
      overallScore: score,
    );
  }

  double _dist(LandmarkPoint? a, LandmarkPoint? b) {
    if (a == null || b == null) return 0;
    final dx = a.x - b.x;
    final dy = a.y - b.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  double _pctDiff(double a, double b) {
    final avg = (a + b) / 2;
    if (avg == 0) return 0;
    return ((a - b).abs() / avg) * 100;
  }
}
