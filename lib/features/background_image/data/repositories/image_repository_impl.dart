import 'dart:io';
import 'package:body_lens/core/errors/failures.dart';
import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/background_image/data/datasources/image_picker_datasource.dart';
import 'package:body_lens/features/background_image/domain/repositories/image_repository.dart';

final class ImageRepositoryImpl implements ImageRepository {
  const ImageRepositoryImpl(this._dataSource);
  final ImagePickerDataSource _dataSource;

  @override
  Future<Result<File>> pickFromGallery() => _pick(_dataSource.pickFromGallery);

  @override
  Future<Result<File>> pickFromCamera() => _pick(_dataSource.pickFromCamera);

  Future<Result<File>> _pick(Future<File?> Function() picker) async {
    try {
      final file = await picker();
      if (file == null) return const Err(ImagePickCancelledFailure());
      return Ok(file);
    } catch (e) {
      return Err(ImagePickFailure(e.toString()));
    }
  }
}
