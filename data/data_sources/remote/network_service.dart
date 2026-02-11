import 'package:dio/dio.dart';
import 'retry_interceptor.dart';

class NetworkService {
  final Dio _dio;

  NetworkService(this._dio) {
    _dio.interceptors.add(RetryInterceptor());
    _dio.options.connectTimeout = 5000;
    _dio.options.receiveTimeout = 5000;
    _dio.options.headers = {
      'Connection': 'keep-alive',
    };
  }

  Future<Response> uploadStream(String url, Stream data) async {
    final Options options = Options(
      headers: {
        'Content-Type': 'application/octet-stream',
      },
    );
    return await _dio.post(
      url,
      data: data,
      options: options,
    );
  }
}