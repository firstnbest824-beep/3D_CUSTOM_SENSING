class HistoricalDataFilter {
  List<HistoricalDataPoint> filterByDate(
    List<HistoricalDataPoint> dataPoints,
    DateTime startDate,
    DateTime endDate,
  ) {
    return dataPoints.where((point) {
      return point.time.isAfter(startDate) &&
          point.time.isBefore(endDate);
    }).toList();
  }
}