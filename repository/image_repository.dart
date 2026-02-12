class ImageRepository {
  final Dio _dio;

  ImageRepository(this._dio);

  Future<InferenceResultModel> replicateImage(ImageModel image) async {
    final response = await _dio.post(
      '/replicate',
      data: image.toByteArray(),
      options: Options(
        contentType: 'application/octet-stream',
      ),
    );

    return InferenceResultModel.fromJson(response.data);
  }
}