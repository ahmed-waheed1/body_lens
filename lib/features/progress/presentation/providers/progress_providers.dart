import 'package:body_lens/core/providers/shared_preferences_provider.dart';
import 'package:body_lens/features/progress/data/datasources/progress_local_datasource.dart';
import 'package:body_lens/features/progress/data/repositories/progress_repository_impl.dart';
import 'package:body_lens/features/progress/domain/repositories/progress_repository.dart';
import 'package:body_lens/features/progress/domain/usecases/delete_record_use_case.dart';
import 'package:body_lens/features/progress/domain/usecases/get_history_use_case.dart';
import 'package:body_lens/features/progress/domain/usecases/save_analysis_use_case.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _progressDataSourceProvider = Provider<ProgressLocalDataSource>(
  (ref) => ProgressLocalDataSourceImpl(ref.watch(sharedPreferencesProvider)),
);

final _progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => ProgressRepositoryImpl(ref.watch(_progressDataSourceProvider)),
);

final saveAnalysisUseCaseProvider = Provider<SaveAnalysisUseCase>(
  (ref) => SaveAnalysisUseCase(ref.watch(_progressRepositoryProvider)),
);

final getHistoryUseCaseProvider = Provider<GetHistoryUseCase>(
  (ref) => GetHistoryUseCase(ref.watch(_progressRepositoryProvider)),
);

final deleteRecordUseCaseProvider = Provider<DeleteRecordUseCase>(
  (ref) => DeleteRecordUseCase(ref.watch(_progressRepositoryProvider)),
);
