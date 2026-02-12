class ErrorHandler {
  static void handleCameraError(CameraException e) {
    if (e is CameraAccessDeniedException) {
      _showUserMessage('Camera permission denied');
    } else if (e is CameraDeviceNotFoundException) {
      _showUserMessage('Camera not found');
    } else {
      _showUserMessage('Failed to access camera');
    }
  }

  static void handleNetworkError(DioError e) {
    if (e.type == DioErrorType.connectTimeout) {
      _showUserMessage('Connection timed out');
    } else if (e.response != null) {
      _showUserMessage('Server responded with ${e.response.statusCode}');
    } else {
      _showUserMessage('Failed to connect to server');
    }
  }

  static void _showUserMessage(String message) {
    // Implement your snack bar or alert dialog here
    print('ERROR MESSAGE: $message');
  }
}