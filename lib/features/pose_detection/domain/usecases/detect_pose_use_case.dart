import 'dart:io';
import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/pose_detection/domain/entities/pose_result.dart';
import 'package:body_lens/features/pose_detection/domain/repositories/pose_repository.dart';

final class DetectPoseUseCase {
  const DetectPoseUseCase(this._repository);
  final PoseRepository _repository;

  Future<Result<PoseResult>> call(File image) => _repository.detectFromFile(image);
}
