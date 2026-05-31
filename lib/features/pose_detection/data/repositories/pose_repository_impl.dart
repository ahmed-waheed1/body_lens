import 'dart:io';

import 'package:body_lens/core/errors/failures.dart';
import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/pose_detection/data/datasources/pose_detector_datasource.dart';
import 'package:body_lens/features/pose_detection/domain/entities/pose_result.dart';
import 'package:body_lens/features/pose_detection/domain/repositories/pose_repository.dart';

final class PoseRepositoryImpl implements PoseRepository {
  const PoseRepositoryImpl(this._dataSource);
  final PoseDetectorDataSource _dataSource;

  @override
  Future<Result<PoseResult>> detectFromFile(File image) async {
    try {
      final result = await _dataSource.detectFromFile(image);
      if (result == null) return const Err(NoPoseDetectedFailure());
      return Ok(result);
    } catch (e) {
      return Err(PoseDetectionFailure(e.toString()));
    }
  }
}
