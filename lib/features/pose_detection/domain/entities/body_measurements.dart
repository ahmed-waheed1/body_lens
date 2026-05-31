import 'package:flutter/foundation.dart';

@immutable
class BodyMeasurements {
  const BodyMeasurements({
    required this.shoulderWidth,
    required this.hipWidth,
    required this.torsoLength,
    required this.leftArmLength,
    required this.rightArmLength,
    required this.leftLegLength,
    required this.rightLegLength,
    required this.shoulderToHipRatio,
    this.leftKneeAngle,
    this.rightKneeAngle,
    this.leftElbowAngle,
    this.rightElbowAngle,
  });

  /// All lengths are normalised by estimated body height (0.0 – 1.0).
  final double shoulderWidth;
  final double hipWidth;
  final double torsoLength;
  final double leftArmLength;
  final double rightArmLength;
  final double leftLegLength;
  final double rightLegLength;
  final double shoulderToHipRatio;

  /// Joint angles in degrees.
  final double? leftKneeAngle;
  final double? rightKneeAngle;
  final double? leftElbowAngle;
  final double? rightElbowAngle;

  Map<String, dynamic> toJson() => {
        'shoulderWidth': shoulderWidth,
        'hipWidth': hipWidth,
        'torsoLength': torsoLength,
        'leftArmLength': leftArmLength,
        'rightArmLength': rightArmLength,
        'leftLegLength': leftLegLength,
        'rightLegLength': rightLegLength,
        'shoulderToHipRatio': shoulderToHipRatio,
        if (leftKneeAngle != null) 'leftKneeAngle': leftKneeAngle,
        if (rightKneeAngle != null) 'rightKneeAngle': rightKneeAngle,
        if (leftElbowAngle != null) 'leftElbowAngle': leftElbowAngle,
        if (rightElbowAngle != null) 'rightElbowAngle': rightElbowAngle,
      };

  factory BodyMeasurements.fromJson(Map<String, dynamic> json) =>
      BodyMeasurements(
        shoulderWidth: (json['shoulderWidth'] as num).toDouble(),
        hipWidth: (json['hipWidth'] as num).toDouble(),
        torsoLength: (json['torsoLength'] as num).toDouble(),
        leftArmLength: (json['leftArmLength'] as num).toDouble(),
        rightArmLength: (json['rightArmLength'] as num).toDouble(),
        leftLegLength: (json['leftLegLength'] as num).toDouble(),
        rightLegLength: (json['rightLegLength'] as num).toDouble(),
        shoulderToHipRatio: (json['shoulderToHipRatio'] as num).toDouble(),
        leftKneeAngle: (json['leftKneeAngle'] as num?)?.toDouble(),
        rightKneeAngle: (json['rightKneeAngle'] as num?)?.toDouble(),
        leftElbowAngle: (json['leftElbowAngle'] as num?)?.toDouble(),
        rightElbowAngle: (json['rightElbowAngle'] as num?)?.toDouble(),
      );
}
