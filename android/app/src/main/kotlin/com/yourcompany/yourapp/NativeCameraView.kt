class NativeCameraView {
  fun captureImageWithMetadata(): Pair<Bitmap, Metadata> {
    val metadata = Metadata(
      timestamp = Date().time,
      cameraParams = CameraParams(
        focalLength = 1.0,
        sensorSize = 1.0,
        aperture = 1.0,
      ),
      gps = null,
    )
    return Pair(createBitmap(), metadata)
  }

  private fun createBitmap(): Bitmap {
    // Implement bitmap creation
  }
}