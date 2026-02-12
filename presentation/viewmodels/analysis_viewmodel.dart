import 'package:domain/usecases/perform_analysis_usecase.dart';
import 'package:flutter/foundation.dart';

class AnalysisViewModel with ChangeNotifier {
  String _latency = '';
  bool _isProcessing = false;
  String? _error;

  String get latency => _latency;
  bool get isProcessing => _isProcessing;
  String? get error => _error;

  final PerformAnalysisUseCase _useCase;

  AnalysisViewModel(this._useCase);

  Future<void> startAnalysis(CameraCaptureData data) async {
    _isProcessing = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _useCase.execute(data);
      _latency = 'Latency: ${result.latency}ms';
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isProcessing = false;
    }
  }
}