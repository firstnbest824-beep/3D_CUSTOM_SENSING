import 'package:dio/dio.dart';

class ErrorHandler {
  static void handleDioError(DioError error) {
    if (error.type == DioErrorType.connectTimeout) {
      throw SessionError('Connection timeout');
    } else if (error.type == DioErrorType.receiveTimeout) {
      throw SessionError('Receive timeout');
    } else if (error.type == DioErrorType.response) {
      throw SessionError(error.response!.data['message']);
    } else {
      throw SessionError('Unknown error');
    }
  }
}