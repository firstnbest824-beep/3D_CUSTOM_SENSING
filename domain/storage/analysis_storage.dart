import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

abstract class AnalysisStorage {
  Future<void> saveAnalysisResult(AnalysisResult result);
  Future<List<AnalysisResult>> getAnalysisHistory();
}

class SharedPreferencesAnalysisStorage implements AnalysisStorage {
  static const String _key = 'analysis_results';

  final SharedPreferences _prefs;

  SharedPreferencesAnalysisStorage(this._prefs);

  @override
  Future<void> saveAnalysisResult(AnalysisResult result) async {
    final results = await getAnalysisHistory();
    results.insert(0, result);
    final json = results.map((r) => r.toJson()).toList();
    await _prefs.setString(_key, jsonEncode(json));
  }

  @override
  Future<List<AnalysisResult>> getAnalysisHistory() async {
    final json = _prefs.getString(_key);
    if (json == null) return [];
    return (jsonDecode(json) as List)
        .map((map) => AnalysisResult.fromJson(map))
        .toList();
  }
}