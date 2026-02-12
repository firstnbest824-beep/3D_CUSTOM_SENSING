import 'package:dio/dio.dart';

class DioClient {
  late Dio _dio;

  DioClient() {
    _dio = Dio(
      BaseOptions(
        sendTimeout: const Duration(milliseconds: 500),
        receiveTimeout: const Duration(milliseconds: 500),
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options) {
          print('REQUEST: ${options.method} ${options.path}');
          return options;
        },
        onResponse: (response) {
          print('RESPONSE: ${response.statusCode}');
          return response;
        },
        onError: (error) {
          print('ERROR: ${error.message}');
          return error;
        },
      ),
    );
  }

  Dio get dio => _dio;
}