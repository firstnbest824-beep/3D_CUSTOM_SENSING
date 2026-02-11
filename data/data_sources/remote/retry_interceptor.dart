import 'package:dio/dio.dart';

class RetryInterceptor with Interceptor {
  @override
  Future<void> onError(DioError err, ErrorInterceptorHandler handler) async {
    final Options options = err.requestOptions;
    final int maxRetries = 3;
    int retryCount = 0;

    while (retryCount < maxRetries) {
      try {
        retryCount++;
        final Response response = await handler.retry(err.requestOptions);
        return response;
      } on DioError catch (e) {
        if (retryCount >= maxRetries) {
          rethrow;
        }
        await Future.delayed(Duration(milliseconds: 500 * retryCount));
      }
    }
  }
}