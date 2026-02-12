class HistoricalDataViewModel with ChangeNotifier {
  final FetchHistoricalDataUseCase _useCase;
  HistoricalDataEntity? _historicalData;
  
  HistoricalDataViewModel(this._useCase);
  
  Future<void> fetchHistoricalData(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      _historicalData = await _useCase.execute(startDate, endDate);
      notifyListeners();
    } catch (e) {
      // 에러 처리 로직
    }
  }
  
  HistoricalDataEntity? get historicalData => _historicalData;
}