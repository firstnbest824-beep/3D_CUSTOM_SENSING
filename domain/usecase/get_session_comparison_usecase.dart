class GetSessionComparisonUseCase {
  final SessionComparisonRepository _repository;

  GetSessionComparisonUseCase(this._repository);

  Future<SessionComparisonData> execute(String sessionId) async {
    final comparisonData = await _repository.getSessionComparison(sessionId);
    return _processComparisonResult(comparisonData);
  }

  SessionComparisonData _processComparisonResult(ComparisonData data) {
    // 비교 결과 분석 및 반환 로직 구현
    return SessionComparisonData(
      sessionId: data.sessionId,
      comparisonData: data.samples,
      result: data.result,
    );
  }
}