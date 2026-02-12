import 'package:dio/dio.dart';

class DioClient {
  final Dio _dio;

  DioClient(this._dio);

  factory DioClient.create() {
    final dio = Dio();
    dio.options.baseUrl = 'http://192.168.0.100:8000';
    dio.options.connectTimeout = 5000;
    dio.options.receiveTimeout = 3000;
    return DioClient(dio);
  }

  Future<ResponseBody> sendImage(RequestOptions options) async {
    try {
      final response = await _dio.post(
        '/process-image',
        options: options,
      );
      return response.data;
    } on DioError catch (e) {
      throw Exception('Failed to send image: ${e.message}');
    }
  }
}