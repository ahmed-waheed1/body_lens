import 'dart:io';
import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/pose_detection/domain/entities/pose_result.dart';

abstract interface class PoseRepository {
  Future<Result<PoseResult>> detectFromFile(File image);
}
