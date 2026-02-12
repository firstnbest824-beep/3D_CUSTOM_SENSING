abstract class CaptureAndCompareRepository {
  Future<void> captureImage();
  Future<void> compareImages();
}