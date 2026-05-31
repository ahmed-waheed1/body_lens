import 'dart:io';
import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/background_image/domain/repositories/image_repository.dart';

enum ImageSourceType { gallery, camera }

final class PickImageUseCase {
  const PickImageUseCase(this._repository);
  final ImageRepository _repository;

  Future<Result<File>> call(ImageSourceType source) => switch (source) {
        ImageSourceType.gallery => _repository.pickFromGallery(),
        ImageSourceType.camera => _repository.pickFromCamera(),
      };
}
