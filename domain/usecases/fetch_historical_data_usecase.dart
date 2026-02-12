class FetchHistoricalDataUseCase {
  final HistoricalDataRepository _repository;
  
  FetchHistoricalDataUseCase(this._repository);
  
  Future<HistoricalDataEntity> execute(
    DateTime startDate,
    DateTime endDate,
  ) async {
    return await _repository.fetchHistoricalData(
      startDate: startDate,
      endDate: endDate,
    );
  }
}