import 'package:dio/dio.dart';

class HttpHelper {
  static Dio createSecureClient() {
    final dio = Dio();
    dio.options.baseUrl = 'https://your-api.com/api/v1';
    dio.interceptors.add(AuthInterceptor());
    return dio;
  }
}