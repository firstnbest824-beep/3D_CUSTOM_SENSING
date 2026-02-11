import 'package:dio/dio.dart';
import 'package:http_client/http_client.dart';
  
class DioClient {
  final Dio _dio;
  
  DioClient(this._dio) {
    _dio.options.baseUrl = 'https://your-base-url.com';
    _dio.interceptors.add(LogInterceptor(
      request: true,
      response: true,
      error: true,
    ));
  }
  
  Future<IOClient> get client async {
    _dio.httpClientAdapter = HttpClientAdapter(
      HttpClient(
        connectionTimeout: const Duration(seconds: 10),
      ),
    );
    return _dio.httpClientAdapter;
  }
}