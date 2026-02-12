class HTTPClient {
  final CustomDioClient _dioClient;

  HTTPClient(this._dioClient);

  Future<ResponseBody> get(String endpoint) async {
    final dio = await _dioClient.getDio();
    final response = await dio.get(endpoint);
    return response.data;
  }

  Future<ResponseBody> post(String endpoint, dynamic data) async {
    final dio = await _dioClient.getDio();
    final response = await dio.post(endpoint, data: data);
    return response.data;
  }
}