void main() {
  test('test image capture with metadata', () async {
    final repository = MockCameraRepository();
    final useCase = ImageCaptureUseCase(repository);
    
    final metadata = Metadata(
      timestamp: DateTime.now(),
      cameraParams: CameraParams(
        focalLength: 1.0,
        sensorSize: 1.0,
        aperture: 1.0,
      ),
      gps: null,
    );

    await useCase.execute(metadata);
    
    verify(repository.captureImage(metadata));
  });
}