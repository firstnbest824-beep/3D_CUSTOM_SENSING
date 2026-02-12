class DioClient {
  final Dio _dio;

  DioClient(this._dio) {
    _setup();
  }

  void _setup() {
    _dio.options.baseUrl = 'https://your-api-base-url.com';
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options) async {
          final token = await _getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return options;
        },
      ),
    );
    _dio.interceptors.add(RetryInterceptor());
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }
}

class RetryInterceptor with Interceptor {
  @override
  Future<void> onError(DioError err, ErrorInterceptorHandler handler) async {
    if (err.response != null && err.response!.statusCode == 401) {
      final refreshToken = await _getRefreshToken();
      if (refreshToken != null) {
        try {
          final newToken = await _refreshToken(refreshToken);
          err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
          handler.resolve(
            Response(
              requestOptions: err.requestOptions,
              data: err.response?.data,
              statusCode: err.response?.statusCode,
            ),
          );
        } catch (e) {
          handler.reject(err);
        }
      } else {
        handler.reject(err);
      }
    } else {
      handler.reject(err);
    }
  }

  Future<String?> _getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('refreshToken');
  }

  Future<String> _refreshToken(String refreshToken) async {
    final response = await Dio().post('/auth/refresh-token', data: {
      'refreshToken': refreshToken,
    });
    return response.data['token'];
  }
}