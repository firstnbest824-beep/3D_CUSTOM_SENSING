class NetworkProvider {
  Dio _dio;

  NetworkProvider() {
    _dio = Dio();
    _dio.options.baseUrl = 'http://localhost:8000';
  }

  Future<InferenceResultModel> sendImage(Uint8List imageData) async {
    try {
      final response = await _dio.post(
        '/replicate',
        data: imageData,
        options: Options(
          contentType: 'application/octet-stream',
        ),
      );

      return InferenceResultModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}