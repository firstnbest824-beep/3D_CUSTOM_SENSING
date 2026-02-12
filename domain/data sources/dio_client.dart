import 'package:dio/dio.dart';

class DioClient {
  final Dio _dio;

  DioClient(this._dio);

  Future<CancellableToken> sendStream(String stream) async {
    final transmissionStartTime = DateTime.now();
    final options = Options(
      headers: {
        'Content-Type': 'application/octet-stream',
      },
    );

    final response = await _dio.post(
      '/analyze',
      data: stream.bytes,
      options: options,
      onSendProgress: (int sent, int total) {
        // Handle progress
      },
    );

    final transmissionTime = DateTime.now();
    final transmissionDuration = transmissionTime.difference(transmissionStartTime).inMilliseconds;

    return response;
  }
}