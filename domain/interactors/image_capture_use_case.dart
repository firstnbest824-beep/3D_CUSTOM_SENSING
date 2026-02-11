class ImageCaptureUseCase {
  final CameraRepository _repository;

  ImageCaptureUseCase(this._repository);

  Future<void> execute(Metadata metadata) async {
    await _repository.captureImage(metadata);
  }
}