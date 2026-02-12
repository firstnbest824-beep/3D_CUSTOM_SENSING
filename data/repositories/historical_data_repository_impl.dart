class HistoricalDataRepositoryImpl implements HistoricalDataRepository {
  final Dio _dio;
  final HistoricalDataAdapter _adapter;
  
  HistoricalDataRepositoryImpl(
    this._dio,
    this._adapter,
  );
  
  @override
  Future<HistoricalDataEntity> fetchHistoricalData({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final response = await _dio.get(
      '/historical-data',
      queryParameters: {
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
      },
    );
    
    return _adapter.adapt(response.data);
  }
}