import 'package:logger/logger.dart';

class Logger {
  static final _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2, // Number of method calls to be displayed
      errorMethodCount: 8, // Number of method calls if stack trace is needed
    ),
  );

  static void logEvent(String event) {
    _logger.i('Event: $event');
  }

  static void logNetworkRequest(String method, String path) {
    _logger.i('REQUEST: $method $path');
  }

  static void logNetworkResponse(int statusCode, dynamic data) {
    _logger.i('RESPONSE: $statusCode $data');
  }

  static void logError(dynamic error, StackTrace? stackTrace) {
    _logger.e('Error occurred', error, stackTrace);
  }

  static void logPerformance(String metric, dynamic value) {
    _logger.i('PERFORMANCE: $metric $value');
  }
}