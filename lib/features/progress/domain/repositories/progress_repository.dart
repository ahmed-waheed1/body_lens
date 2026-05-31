import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/progress/domain/entities/analysis_record.dart';

abstract interface class ProgressRepository {
  Future<Result<bool>> saveRecord(AnalysisRecord record);
  Future<Result<List<AnalysisRecord>>> getHistory();
  Future<Result<bool>> deleteRecord(String id);
}
