class CaptureMetadata {
  final DateTime timestamp;
  final Map<String, dynamic> cameraParams;
  final Map<String, dynamic>? gps;

  CaptureMetadata({
    required this.timestamp,
    required this.cameraParams,
    this.gps,
  });

  factory CaptureMetadata.fromJson(Map<String, dynamic> json) {
    return CaptureMetadata(
      timestamp: DateTime.parse(json['timestamp']),
      cameraParams: json['cameraParams'] as Map<String, dynamic>,
      gps: json['gps'] != null ? json['gps'] as Map<String, dynamic> : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'cameraParams': cameraParams,
      'gps': gps,
    };
  }
}