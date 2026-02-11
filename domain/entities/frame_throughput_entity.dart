class FrameThroughputEntity {
  final double framesPerSecond;
  final String networkCondition;
  final DateTime timestamp;

  FrameThroughputEntity({
    required this.framesPerSecond,
    required this.networkCondition,
    required this.timestamp,
  });
}