class SessionLog {
  final String timestamp;
  final double volume;
  final double blockagePercentage;

  SessionLog({
    required this.timestamp,
    required this.volume,
    required this.blockagePercentage,
  });
}