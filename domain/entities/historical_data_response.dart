class HistoricalDataResponse {
  final HistoricalDataEntity data;
  final DateTime requestTimestamp;
  final int statusCode;
  
  HistoricalDataResponse({
    required this.data,
    required this.requestTimestamp,
    required this.statusCode,
  });
}