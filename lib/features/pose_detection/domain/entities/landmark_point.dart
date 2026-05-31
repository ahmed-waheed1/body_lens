import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class LandmarkPoint {
  const LandmarkPoint({
    required this.type,
    required this.x,
    required this.y,
    required this.z,
    required this.likelihood,
  });

  final PoseLandmarkType type;
  final double x;
  final double y;
  final double z;
  final double likelihood;
}
