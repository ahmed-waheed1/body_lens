import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/progress/domain/entities/analysis_record.dart';
import 'package:body_lens/features/progress/domain/repositories/progress_repository.dart';

final class GetHistoryUseCase {
  const GetHistoryUseCase(this._repository);
  final ProgressRepository _repository;

  Future<Result<List<AnalysisRecord>>> call() => _repository.getHistory();
}
