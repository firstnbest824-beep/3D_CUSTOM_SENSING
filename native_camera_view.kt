// Native 카메라에서 캡처한 이미지 데이터를 Flutter로 전송
private fun sendCapturedImageData(capturedImage: String) {
  // 플랫폼 채널을 통해 데이터 전송
  _channel.invokeMethod("captureImage", capturedImage)
}