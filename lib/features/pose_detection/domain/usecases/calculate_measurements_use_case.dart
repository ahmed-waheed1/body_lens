import 'dart:math' as math;
import 'package:body_lens/features/pose_detection/domain/entities/body_measurements.dart';
import 'package:body_lens/features/pose_detection/domain/entities/landmark_point.dart';
import 'package:body_lens/features/pose_detection/domain/entities/pose_result.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

final class CalculateMeasurementsUseCase {
  const CalculateMeasurementsUseCase();

  BodyMeasurements call(PoseResult pose) {
    LandmarkPoint? p(PoseLandmarkType t) => pose.get(t);

    final leftShoulder = p(PoseLandmarkType.leftShoulder);
    final rightShoulder = p(PoseLandmarkType.rightShoulder);
    final leftHip = p(PoseLandmarkType.leftHip);
    final rightHip = p(PoseLandmarkType.rightHip);
    final leftElbow = p(PoseLandmarkType.leftElbow);
    final rightElbow = p(PoseLandmarkType.rightElbow);
    final leftWrist = p(PoseLandmarkType.leftWrist);
    final rightWrist = p(PoseLandmarkType.rightWrist);
    final leftKnee = p(PoseLandmarkType.leftKnee);
    final rightKnee = p(PoseLandmarkType.rightKnee);
    final leftAnkle = p(PoseLandmarkType.leftAnkle);
    final rightAnkle = p(PoseLandmarkType.rightAnkle);
    final nose = p(PoseLandmarkType.nose);

    final shoulderWidth = _dist(leftShoulder, rightShoulder);
    final hipWidth = _dist(leftHip, rightHip);

    final midShoulder = _midpoint(leftShoulder, rightShoulder);
    final midHip = _midpoint(leftHip, rightHip);
    final midAnkle = _midpoint(leftAnkle, rightAnkle);

    final torsoLength = _dist(midShoulder, midHip);
    final leftArmLength =
        _dist(leftShoulder, leftElbow) + _dist(leftElbow, leftWrist);
    final rightArmLength =
        _dist(rightShoulder, rightElbow) + _dist(rightElbow, rightWrist);
    final leftLegLength =
        _dist(leftHip, leftKnee) + _dist(leftKnee, leftAnkle);
    final rightLegLength =
        _dist(rightHip, rightKnee) + _dist(rightKnee, rightAnkle);

    final bodyHeight =
        _estimateBodyHeight(nose, midShoulder, midHip, midAnkle);
    final ref = bodyHeight > 0 ? bodyHeight : 1.0;

    return BodyMeasurements(
      shoulderWidth: shoulderWidth / ref,
      hipWidth: hipWidth / ref,
      torsoLength: torsoLength / ref,
      leftArmLength: leftArmLength / ref,
      rightArmLength: rightArmLength / ref,
      leftLegLength: leftLegLength / ref,
      rightLegLength: rightLegLength / ref,
      shoulderToHipRatio: hipWidth > 0 ? shoulderWidth / hipWidth : 0,
      leftKneeAngle: _angle(leftHip, leftKnee, leftAnkle),
      rightKneeAngle: _angle(rightHip, rightKnee, rightAnkle),
      leftElbowAngle: _angle(leftShoulder, leftElbow, leftWrist),
      rightElbowAngle: _angle(rightShoulder, rightElbow, rightWrist),
    );
  }

  double _dist(LandmarkPoint? a, LandmarkPoint? b) {
    if (a == null || b == null) return 0;
    return math.sqrt(
      math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2),
    );
  }

  LandmarkPoint? _midpoint(LandmarkPoint? a, LandmarkPoint? b) {
    if (a == null || b == null) return null;
    return LandmarkPoint(
      type: a.type,
      x: (a.x + b.x) / 2,
      y: (a.y + b.y) / 2,
      z: (a.z + b.z) / 2,
      likelihood: math.min(a.likelihood, b.likelihood),
    );
  }

  double _estimateBodyHeight(
    LandmarkPoint? head,
    LandmarkPoint? midShoulder,
    LandmarkPoint? midHip,
    LandmarkPoint? midAnkle,
  ) {
    if (head != null && midAnkle != null) return _dist(head, midAnkle);
    if (midShoulder != null && midAnkle != null) {
      return _dist(midShoulder, midAnkle) * 1.15;
    }
    return 0;
  }

  double? _angle(LandmarkPoint? a, LandmarkPoint? b, LandmarkPoint? c) {
    if (a == null || b == null || c == null) return null;
    final bax = a.x - b.x;
    final bay = a.y - b.y;
    final bcx = c.x - b.x;
    final bcy = c.y - b.y;
    final dot = bax * bcx + bay * bcy;
    final magA = math.sqrt(bax * bax + bay * bay);
    final magC = math.sqrt(bcx * bcx + bcy * bcy);
    if (magA == 0 || magC == 0) return null;
    return math.acos((dot / (magA * magC)).clamp(-1.0, 1.0)) * 180 / math.pi;
  }
}
