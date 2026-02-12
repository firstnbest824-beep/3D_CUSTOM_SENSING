import 'package:meta/meta.dart";

class CameraCaptureData {
  final String imageStream;
  final DateTime captureTime;

  CameraCaptureData({required this.imageStream, required this.captureTime});
}

class AnalysisResult {
  final DateTime captureTime;
  final DateTime transmissionTime;
  final DateTime responseTime;
  final int latency;
  final String result;

  AnalysisResult({
    required this.captureTime,
    required this.transmissionTime,
    required this.responseTime,
    required this.latency,
    required this.result,
  });
}

abstract class CameraAnalysisDataSource {
  Future<AnalysisResult> analyze(CameraCaptureData data);
}

class CameraAnalysisImpl implements CameraAnalysisDataSource {
  final DioClient _dioClient;

  CameraAnalysisImpl(this._dioClient);

  @override
  Future<AnalysisResult> analyze(CameraCaptureData data) async {
    try {
      final transmissionStartTime = DateTime.now();
      final response = await _dioClient.sendStream(data.imageStream);
      final responseTime = DateTime.now();
      final latency = responseTime.difference(transmissionStartTime).inMilliseconds;

      return AnalysisResult(
        captureTime: data.captureTime,
        transmissionTime: transmissionStartTime,
        responseTime: responseTime,
        latency: latency,
        result: response.result,
      );
    } catch (e) {
      print('Error analyzing data: $e');
      throw Exception('Failed to analyze data');
    }
  }
}