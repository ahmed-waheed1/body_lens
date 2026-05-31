import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/progress/domain/entities/analysis_record.dart';
import 'package:body_lens/features/progress/presentation/providers/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final historyNotifierProvider =
    AsyncNotifierProvider<HistoryNotifier, List<AnalysisRecord>>(
  HistoryNotifier.new,
);

final class HistoryNotifier extends AsyncNotifier<List<AnalysisRecord>> {
  @override
  Future<List<AnalysisRecord>> build() async {
    final result = await ref.read(getHistoryUseCaseProvider)();
    return switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw Exception(failure.message),
    };
  }

  Future<void> refresh() => update((_) async {
        final result = await ref.read(getHistoryUseCaseProvider)();
        return switch (result) {
          Ok(:final value) => value,
          Err(:final failure) => throw Exception(failure.message),
        };
      });

  Future<void> delete(String id) async {
    await ref.read(deleteRecordUseCaseProvider)(id);
    ref.invalidateSelf();
  }
}
