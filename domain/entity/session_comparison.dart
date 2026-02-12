class SessionComparisonData {
  final String sessionId;
  final List<ComparisonSample> comparisonData;
  final ComparisonResult? result;

  SessionComparisonData({
    required this.sessionId,
    required this.comparisonData,
    this.result,
  });
}