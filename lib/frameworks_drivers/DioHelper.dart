import 'package:dio/dio.dart';

class DioHelper {
  final Dio _dio;

  DioHelper(this._dio) {
    _dio.options.baseUrl = 'https://your-server.com/api/';
    _dio.options.connectTimeout = 500;
    _dio.options.receiveTimeout = 500;
  }

  Future<Response> get(String path) async {
    try {
      final response = await _dio.get(path);
      return response;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Response> post(String path, dynamic data) async {
    try {
      final response = await _dio.post(path, data: data);
      return response;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}