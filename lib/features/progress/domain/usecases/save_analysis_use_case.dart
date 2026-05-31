import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/progress/domain/entities/analysis_record.dart';
import 'package:body_lens/features/progress/domain/repositories/progress_repository.dart';

final class SaveAnalysisUseCase {
  const SaveAnalysisUseCase(this._repository);
  final ProgressRepository _repository;

  Future<Result<bool>> call(AnalysisRecord record) =>
      _repository.saveRecord(record);
}
