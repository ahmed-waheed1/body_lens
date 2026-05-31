import 'package:body_lens/core/errors/failures.dart';
import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/progress/data/datasources/progress_local_datasource.dart';
import 'package:body_lens/features/progress/domain/entities/analysis_record.dart';
import 'package:body_lens/features/progress/domain/repositories/progress_repository.dart';

final class ProgressRepositoryImpl implements ProgressRepository {
  const ProgressRepositoryImpl(this._dataSource);
  final ProgressLocalDataSource _dataSource;

  @override
  Future<Result<bool>> saveRecord(AnalysisRecord record) async {
    try {
      await _dataSource.saveRecord(record);
      return const Ok(true);
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<AnalysisRecord>>> getHistory() async {
    try {
      final records = await _dataSource.getHistory();
      return Ok(records);
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<bool>> deleteRecord(String id) async {
    try {
      await _dataSource.deleteRecord(id);
      return const Ok(true);
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }
}
