import 'dart:io';
import 'package:image_picker/image_picker.dart';

abstract interface class ImagePickerDataSource {
  Future<File?> pickFromGallery();
  Future<File?> pickFromCamera();
}

final class ImagePickerDataSourceImpl implements ImagePickerDataSource {
  const ImagePickerDataSourceImpl(this._picker);
  final ImagePicker _picker;

  @override
  Future<File?> pickFromGallery() => _pick(ImageSource.gallery);

  @override
  Future<File?> pickFromCamera() => _pick(ImageSource.camera);

  Future<File?> _pick(ImageSource source) async {
    final xFile = await _picker.pickImage(source: source);
    return xFile != null ? File(xFile.path) : null;
  }
}
