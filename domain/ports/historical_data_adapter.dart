class HistoricalDataAdapter {
  HistoricalDataEntity adapt(Map<String, dynamic> json) {
    return HistoricalDataEntity(
      dataPoints: json['dataPoints']
          .map((point) => HistoricalDataPoint(
                value: point['value'],
                time: DateTime.parse(point['time']),
              ))
          .toList(),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}