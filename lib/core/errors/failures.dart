sealed class Failure {
  const Failure(this.message);
  final String message;
}

final class ImagePickCancelledFailure extends Failure {
  const ImagePickCancelledFailure() : super('Image selection cancelled');
}

final class ImagePickFailure extends Failure {
  const ImagePickFailure(super.message);
}

final class NoPoseDetectedFailure extends Failure {
  const NoPoseDetectedFailure() : super('No pose detected in the image');
}

final class PoseDetectionFailure extends Failure {
  const PoseDetectionFailure(super.message);
}

final class CameraInitFailure extends Failure {
  const CameraInitFailure(super.message);
}

final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

final class ExportFailure extends Failure {
  const ExportFailure(super.message);
}
