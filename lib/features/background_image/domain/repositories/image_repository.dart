import 'dart:io';
import 'package:body_lens/core/result/result.dart';

abstract interface class ImageRepository {
  Future<Result<File>> pickFromGallery();
  Future<Result<File>> pickFromCamera();
}
