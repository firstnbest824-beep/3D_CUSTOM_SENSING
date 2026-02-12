import 'package:domain/data sources/analysis_data_source.dart';
import 'package:domain/storage/analysis_storage.dart';

class PerformAnalysisUseCase {
  final CameraAnalysisDataSource _dataSource;
  final AnalysisStorage _storage;

  PerformAnalysisUseCase(this._dataSource, this._storage);

  Future<AnalysisResult> execute(CameraCaptureData data) async {
    try {
      final result = await _dataSource.analyze(data);
      await _storage.saveAnalysisResult(result);
      return result;
    } catch (e) {
      print('Error performing analysis: $e');
      throw Exception('Failed to perform analysis');
    }
  }
}