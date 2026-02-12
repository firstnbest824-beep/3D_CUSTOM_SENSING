class HistoricalDataEntity {
  final List<HistoricalDataPoint> dataPoints;
  final DateTime timestamp;
  
  HistoricalDataEntity({required this.dataPoints, required this.timestamp});
}

class HistoricalDataPoint {
  final double value;
  final DateTime time;
  
  HistoricalDataPoint({required this.value, required this.time});
}