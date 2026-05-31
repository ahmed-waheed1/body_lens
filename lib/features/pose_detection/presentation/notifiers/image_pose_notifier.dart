import 'dart:io';

import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/pose_detection/domain/entities/body_measurements.dart';
import 'package:body_lens/features/pose_detection/domain/entities/pose_result.dart';
import 'package:body_lens/features/pose_detection/domain/entities/posture_analysis.dart';
import 'package:body_lens/features/pose_detection/domain/entities/symmetry_analysis.dart';
import 'package:body_lens/features/pose_detection/presentation/providers/pose_providers.dart';
import 'package:body_lens/features/progress/domain/entities/analysis_record.dart';
import 'package:body_lens/features/progress/presentation/providers/progress_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class ImagePoseState {
  const ImagePoseState({
    this.image,
    this.poseResult,
    this.measurements,
    this.symmetry,
    this.posture,
    this.isProcessing = false,
    this.showOverlay = true,
    this.errorMessage,
  });

  final File? image;
  final PoseResult? poseResult;
  final BodyMeasurements? measurements;
  final SymmetryAnalysis? symmetry;
  final PostureAnalysis? posture;
  final bool isProcessing;
  final bool showOverlay;
  final String? errorMessage;

  bool get hasResult => poseResult != null;

  ImagePoseState copyWith({
    bool? isProcessing,
    bool? showOverlay,
    String? errorMessage,
  }) =>
      ImagePoseState(
        image: image,
        poseResult: poseResult,
        measurements: measurements,
        symmetry: symmetry,
        posture: posture,
        isProcessing: isProcessing ?? this.isProcessing,
        showOverlay: showOverlay ?? this.showOverlay,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}

final imagePoseNotifierProvider =
    NotifierProvider<ImagePoseNotifier, ImagePoseState>(
  ImagePoseNotifier.new,
);

final class ImagePoseNotifier extends Notifier<ImagePoseState> {
  @override
  ImagePoseState build() => const ImagePoseState();

  Future<void> analyze(File image) async {
    state = state.copyWith(isProcessing: true);

    final result = await ref.read(detectPoseUseCaseProvider)(image);

    switch (result) {
      case Ok(:final value):
        final measurements =
            ref.read(calculateMeasurementsUseCaseProvider)(value);
        final symmetry = ref.read(calculateSymmetryUseCaseProvider)(value);
        final posture = ref.read(calculatePostureUseCaseProvider)(value);

        state = ImagePoseState(
          image: image,
          poseResult: value,
          measurements: measurements,
          symmetry: symmetry,
          posture: posture,
          showOverlay: state.showOverlay,
        );

        // Fire-and-forget save to history
        final record = AnalysisRecord(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          imagePath: image.path,
          createdAt: DateTime.now(),
          measurements: measurements,
          symmetry: symmetry,
          posture: posture,
        );
        ref.read(saveAnalysisUseCaseProvider)(record);

      case Err(:final failure):
        state = state.copyWith(
          isProcessing: false,
          errorMessage: failure.message,
        );
    }
  }

  void toggleOverlay() =>
      state = state.copyWith(showOverlay: !state.showOverlay);
}
