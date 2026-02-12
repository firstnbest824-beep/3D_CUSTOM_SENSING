class ImageReplicationUseCase {
  final ImageRepository _repository;

  ImageReplicationUseCase(this._repository);

  Future<InferenceResultModel> replicateImage(ImageModel image) async {
    try {
      final result = await _repository.replicateImage(image);
      return result;
    } catch (e) {
      rethrow;
    }
  }
}