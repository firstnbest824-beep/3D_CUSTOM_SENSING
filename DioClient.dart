dio.options.baseUrl = 'http://your-fastapi-server:8000';
dio.options.connectTimeout = 5000;
dio.options.receiveTimeout = 5000;
dio.options.maxConnectAttempts = 3;
dio.options.headers['Connection'] = 'keep-alive';

dio.interceptors.add(
  InterceptorsWrapper(
    onRequest: (options) async {
      print('REQUEST: ${options.method} ${options.path}');
      return options;
    },
    onResponse: (response) async {
      print('RESPONSE: ${response.statusCode} ${response.data}');
      return response;
    },
    onError: (error) async {
      print('ERROR: ${error.message}');
      return error;
    },
  ),
);