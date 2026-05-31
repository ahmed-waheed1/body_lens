import 'package:body_lens/features/background_image/data/datasources/image_picker_datasource.dart';
import 'package:body_lens/features/background_image/data/repositories/image_repository_impl.dart';
import 'package:body_lens/features/background_image/domain/repositories/image_repository.dart';
import 'package:body_lens/features/background_image/domain/usecases/pick_image_use_case.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

final _imagePickerProvider = Provider<ImagePicker>((_) => ImagePicker());

final _dataSourceProvider = Provider<ImagePickerDataSource>(
  (ref) => ImagePickerDataSourceImpl(ref.read(_imagePickerProvider)),
);

final _repositoryProvider = Provider<ImageRepository>(
  (ref) => ImageRepositoryImpl(ref.read(_dataSourceProvider)),
);

final pickImageUseCaseProvider = Provider<PickImageUseCase>(
  (ref) => PickImageUseCase(ref.read(_repositoryProvider)),
);
