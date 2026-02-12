import 'package:dio/dio.dart';

class DioClient {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://your-server-url.com/api/',
      connectTimeout: 5000,
      receiveTimeout: 3000,
    ),
  );

  static Dio get instance => _dio;
}