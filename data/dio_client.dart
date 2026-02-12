Dio dioClient() {
  final dio = Dio();
  dio.options.baseUrl = 'http://your-server-ip:5000';
  dio.options.connectTimeout = 500; // 500ms
  dio.options.receiveTimeout = 500; // 500ms
  dio.options.headers = {
    'Content-Type': 'application/json',
  };
  return dio;
}