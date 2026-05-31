import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/progress/domain/repositories/progress_repository.dart';

final class DeleteRecordUseCase {
  const DeleteRecordUseCase(this._repository);
  final ProgressRepository _repository;

  Future<Result<bool>> call(String id) => _repository.deleteRecord(id);
}
