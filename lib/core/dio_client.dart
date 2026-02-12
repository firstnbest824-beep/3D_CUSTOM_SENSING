class CustomDioClient {
  final LoadBalancer _loadBalancer;

  CustomDioClient(this._loadBalancer);

  Future<Dio> getDio() async {
    final dio = Dio();
    dio.options.baseUrl = _loadBalancer.nextServer;
    dio.interceptors.add(LogInterceptor(
      request: true,
      response: true,
      error: true,
    ));
    return dio;
  }
}