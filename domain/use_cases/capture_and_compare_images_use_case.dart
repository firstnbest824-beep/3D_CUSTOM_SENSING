class CaptureAndCompareImagesUseCase {
  final CaptureAndCompareRepository _repository;

  CaptureAndCompareImagesUseCase(this._repository);

  Future<void> captureImages() async {
    try {
      await _repository.captureImage();
    } catch (e) {
      // Handle capture error
    }
  }

  Future<void> compareImages() async {
    try {
      await _repository.compareImages();
    } catch (e) {
      // Handle comparison error
    }
  }
}