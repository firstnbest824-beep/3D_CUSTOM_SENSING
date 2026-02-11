import 'package:dio/dio.dart';
import 'package:your_app/config.dart';

class NetworkService {
  final Dio _dio;

  NetworkService(this._dio) {
    _dio.options.baseUrl = Config.serverUrl;
    _dio.options.headers = {
      'Content-Type': 'multipart/form-data',
    };
    _dio.options.receiveTimeout = Config.serverTimeout;
  }

  Future<Response> sendFrame(Frame frame) async {
    final formData = FormData.fromMap({
      'frame': MultipartFile.fromBytes(
        frame.data,
        filename: 'frame.jpg',
        contentType: MediaType.parse('image/jpeg'),
      ),
    });

    return await _dio.post('/process', data: formData);
  }
}