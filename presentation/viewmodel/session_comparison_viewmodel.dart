import 'package:rx_notifier/rx_notifier.dart';

class SessionComparisonViewModel with ViewModel {
  final GetSessionComparisonUseCase _useCase;

  SessionComparisonViewModel(this._useCase);

  final _result = BehaviorSubject<String?>.seeded(null);
  Stream<String?> get result => _result.stream;

  Future<void> compareSession(String sessionId) async {
    try {
      final data = await _useCase.execute(sessionId);
      _result.value = data.result.toString();
    } catch (e) {
      _result.value = 'Error: $e';
    }
  }
}