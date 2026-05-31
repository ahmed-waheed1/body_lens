import 'dart:io';
import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/background_image/domain/usecases/pick_image_use_case.dart';
import 'package:body_lens/features/background_image/presentation/providers/image_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final imageNotifierProvider = NotifierProvider<ImageNotifier, File?>(
  ImageNotifier.new,
);

final class ImageNotifier extends Notifier<File?> {
  @override
  File? build() => null;

  Future<void> pick(ImageSourceType source) async {
    final result = await ref.read(pickImageUseCaseProvider)(source);
    if (result case Ok(:final value)) {
      state = value;
    }
  }
}
