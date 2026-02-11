class GPS {
  final double latitude;
  final double longitude;
  final double accuracy;

  GPS({required this.latitude, required this.longitude, required this.accuracy});

  factory GPS.fromJson(Map<String, dynamic> json) {
    return GPS(
      latitude: json['latitude'] as double,
      longitude: json['longitude'] as double,
      accuracy: json['accuracy'] as double,
    );
  }
}

class CameraParams {
  final double focalLength;
  final double sensorSize;
  final double aperture;

  CameraParams({
    required this.focalLength,
    required this.sensorSize,
    required this.aperture,
  });

  factory CameraParams.fromJson(Map<String, dynamic> json) {
    return CameraParams(
      focalLength: json['focalLength'] as double,
      sensorSize: json['sensorSize'] as double,
      aperture: json['aperture'] as double,
    );
  }
}

class Metadata {
  final DateTime timestamp;
  final CameraParams cameraParams;
  final GPS? gps;

  Metadata({
    required this.timestamp,
    required this.cameraParams,
    this.gps,
  });

  factory Metadata.fromJson(Map<String, dynamic> json) {
    return Metadata(
      timestamp: DateTime.parse(json['timestamp'] as String),
      cameraParams: CameraParams.fromJson(json['cameraParams'] as Map<String, dynamic>),
      gps: json['gps'] != null ? GPS.fromJson(json['gps'] as Map<String, dynamic>) : null,
    );
  }
}