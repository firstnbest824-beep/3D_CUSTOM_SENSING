import 'package:dio/dio.dart';
import 'package:stream/stream.dart';

class NetworkDataSource {
  final Dio _dio = Dio();
  
  NetworkDataSource() {
    _dio.options.baseUrl = 'https://your-api-endpoint.com';
    _dio.options.connectTimeout = 500; // 500ms timeout
    _dio.interceptors.add(LoggingInterceptor());
  }

  Future<void> uploadImageStream(ByteStream byteStream) async {
    final response = await _dio.post(
      '/upload',
      data: byteStream,
      options: Options(
        headers: {
          'Content-Type': 'image/jpeg',
        },
      ),
    );
    
    if (response.statusCode != 200) {
      throw Exception('Server responded with ${response.statusCode}');
    }
  }
}

class LoggingInterceptor with Interceptor {
  @override
  void onRequest(RequestOptions options) {
    print('REQUEST: ${options.method} ${options.path}');
  }

  @override
  void onResponse(Response response) {
    print('RESPONSE: ${response.statusCode} ${response.data}');
  }
}