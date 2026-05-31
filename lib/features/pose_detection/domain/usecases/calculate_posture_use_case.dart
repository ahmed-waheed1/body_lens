import 'package:body_lens/features/pose_detection/domain/entities/landmark_point.dart';
import 'package:body_lens/features/pose_detection/domain/entities/pose_result.dart';
import 'package:body_lens/features/pose_detection/domain/entities/posture_analysis.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

final class CalculatePostureUseCase {
  const CalculatePostureUseCase();

  PostureAnalysis call(PoseResult pose) {
    LandmarkPoint? p(PoseLandmarkType t) => pose.get(t);
    final issues = <PostureIssue>[];

    final lShoulder = p(PoseLandmarkType.leftShoulder);
    final rShoulder = p(PoseLandmarkType.rightShoulder);
    final lHip = p(PoseLandmarkType.leftHip);
    final rHip = p(PoseLandmarkType.rightHip);
    final nose = p(PoseLandmarkType.nose);

    if (lShoulder != null && rShoulder != null) {
      // Shoulder tilt
      final tilt =
          (lShoulder.y - rShoulder.y).abs() / pose.imageHeight * 100;
      if (tilt > 3) {
        issues.add(PostureIssue(
          name: 'Shoulder Imbalance',
          description: 'One shoulder is elevated — common with scoliosis or muscle tension',
          severity: tilt > 6 ? IssueSeverity.moderate : IssueSeverity.mild,
        ));
      }

      if (lHip != null && rHip != null) {
        // Hip tilt
        final hipTilt = (lHip.y - rHip.y).abs() / pose.imageHeight * 100;
        if (hipTilt > 2) {
          issues.add(PostureIssue(
            name: 'Hip Tilt',
            description: 'Hips are not level — may indicate pelvic imbalance',
            severity: hipTilt > 5 ? IssueSeverity.moderate : IssueSeverity.mild,
          ));
        }

        // Lateral trunk lean
        final midShoulderX = (lShoulder.x + rShoulder.x) / 2;
        final midHipX = (lHip.x + rHip.x) / 2;
        final lean =
            (midShoulderX - midHipX).abs() / pose.imageWidth * 100;
        if (lean > 4) {
          issues.add(PostureIssue(
            name: 'Lateral Trunk Lean',
            description: 'Upper body leans to one side relative to hips',
            severity: lean > 8 ? IssueSeverity.moderate : IssueSeverity.mild,
          ));
        }

        // Head misalignment
        if (nose != null) {
          final spineX = (midShoulderX + midHipX) / 2;
          final headOffset =
              (nose.x - spineX).abs() / pose.imageWidth * 100;
          if (headOffset > 4) {
            issues.add(PostureIssue(
              name: 'Head Misalignment',
              description: 'Head is not centred over the spine midline',
              severity:
                  headOffset > 8 ? IssueSeverity.moderate : IssueSeverity.mild,
            ));
          }
        }
      }
    }

    final deduction = issues.fold<double>(
      0,
      (acc, i) => acc + (i.severity == IssueSeverity.moderate ? 20 : 10),
    );
    final score = (100 - deduction).clamp(0.0, 100.0);

    return PostureAnalysis(issues: issues, score: score);
  }
}
