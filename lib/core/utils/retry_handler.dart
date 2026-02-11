class RetryHandler {
  final int _maxRetries = 3;
  final Duration _initialDelay = const Duration(milliseconds: 500);
  
  Future<T> withRetry<T>(Future<T> Function() request) async {
    for (int i = 0; i < _maxRetries; i++) {
      try {
        return await request();
      } catch (e) {
        if (i == _maxRetries - 1) rethrow;
        await Future.delayed(_initialDelay * (i + 1));
      }
    }
    throw Exception('Failed after $_maxRetries retries');
  }
}