import 'package:body_lens/features/pose_detection/domain/entities/body_measurements.dart';
import 'package:body_lens/features/pose_detection/domain/entities/posture_analysis.dart';
import 'package:body_lens/features/pose_detection/domain/entities/symmetry_analysis.dart';
import 'package:flutter/foundation.dart';

@immutable
class AnalysisRecord {
  const AnalysisRecord({
    required this.id,
    required this.imagePath,
    required this.createdAt,
    required this.measurements,
    this.symmetry,
    this.posture,
  });

  final String id;
  final String imagePath;
  final DateTime createdAt;
  final BodyMeasurements measurements;
  final SymmetryAnalysis? symmetry;
  final PostureAnalysis? posture;

  Map<String, dynamic> toJson() => {
        'id': id,
        'imagePath': imagePath,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'measurements': measurements.toJson(),
        if (symmetry != null) 'symmetry': symmetry!.toJson(),
        if (posture != null) 'posture': posture!.toJson(),
      };

  factory AnalysisRecord.fromJson(Map<String, dynamic> json) =>
      AnalysisRecord(
        id: json['id'] as String,
        imagePath: json['imagePath'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
        measurements: BodyMeasurements.fromJson(
            json['measurements'] as Map<String, dynamic>),
        symmetry: json['symmetry'] != null
            ? SymmetryAnalysis.fromJson(
                json['symmetry'] as Map<String, dynamic>)
            : null,
        posture: json['posture'] != null
            ? PostureAnalysis.fromJson(
                json['posture'] as Map<String, dynamic>)
            : null,
      );
}
