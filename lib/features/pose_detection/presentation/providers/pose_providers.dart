import 'package:body_lens/features/pose_detection/data/datasources/pose_detector_datasource.dart';
import 'package:body_lens/features/pose_detection/data/repositories/pose_repository_impl.dart';
import 'package:body_lens/features/pose_detection/domain/repositories/pose_repository.dart';
import 'package:body_lens/features/pose_detection/domain/usecases/calculate_measurements_use_case.dart';
import 'package:body_lens/features/pose_detection/domain/usecases/calculate_posture_use_case.dart';
import 'package:body_lens/features/pose_detection/domain/usecases/calculate_symmetry_use_case.dart';
import 'package:body_lens/features/pose_detection/domain/usecases/detect_pose_use_case.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final poseDetectorDataSourceProvider = Provider<PoseDetectorDataSource>((ref) {
  final ds = PoseDetectorDataSourceImpl();
  ref.onDispose(ds.close);
  return ds;
});

final _poseRepositoryProvider = Provider<PoseRepository>(
  (ref) => PoseRepositoryImpl(ref.read(poseDetectorDataSourceProvider)),
);

final detectPoseUseCaseProvider = Provider<DetectPoseUseCase>(
  (ref) => DetectPoseUseCase(ref.read(_poseRepositoryProvider)),
);

final calculateMeasurementsUseCaseProvider =
    Provider<CalculateMeasurementsUseCase>(
  (_) => const CalculateMeasurementsUseCase(),
);

final calculateSymmetryUseCaseProvider = Provider<CalculateSymmetryUseCase>(
  (_) => const CalculateSymmetryUseCase(),
);

final calculatePostureUseCaseProvider = Provider<CalculatePostureUseCase>(
  (_) => const CalculatePostureUseCase(),
);
