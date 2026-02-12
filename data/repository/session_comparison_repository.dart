abstract class SessionComparisonRepository {
  Future<ComparisonData> getSessionComparison(String sessionId);
}

class SessionComparisonRepositoryImpl implements SessionComparisonRepository {
  final SessionComparisonApiService _apiService;

  SessionComparisonRepositoryImpl(this._apiService);

  @override
  Future<ComparisonData> getSessionComparison(String sessionId) async {
    return await _apiService.getSessionComparison(sessionId);
  }
}