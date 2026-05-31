import 'dart:convert';

import 'package:body_lens/features/progress/domain/entities/analysis_record.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ProgressLocalDataSource {
  Future<void> saveRecord(AnalysisRecord record);
  Future<List<AnalysisRecord>> getHistory();
  Future<void> deleteRecord(String id);
}

final class ProgressLocalDataSourceImpl implements ProgressLocalDataSource {
  const ProgressLocalDataSourceImpl(this._prefs);
  final SharedPreferences _prefs;

  static const _key = 'analysis_history';

  @override
  Future<List<AnalysisRecord>> getHistory() async {
    final raw = _prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    final records = list
        .map((e) => AnalysisRecord.fromJson(e as Map<String, dynamic>))
        .toList();
    records.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return records;
  }

  @override
  Future<void> saveRecord(AnalysisRecord record) async {
    final existing = await getHistory();
    final updated = [record, ...existing];
    await _prefs.setString(_key, jsonEncode(updated.map((r) => r.toJson()).toList()));
  }

  @override
  Future<void> deleteRecord(String id) async {
    final existing = await getHistory();
    final updated = existing.where((r) => r.id != id).toList();
    await _prefs.setString(_key, jsonEncode(updated.map((r) => r.toJson()).toList()));
  }
}
