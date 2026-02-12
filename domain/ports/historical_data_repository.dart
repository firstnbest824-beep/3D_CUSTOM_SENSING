abstract class HistoricalDataRepository {
  Future<HistoricalDataEntity> fetchHistoricalData({
    required DateTime startDate,
    required DateTime endDate,
  });
}