import 'package:dio/dio.dart';
import '../utils/retry_handler.dart';
import '../utils/response_handler.dart';
  
class RemoteDataSource {
  final DioClient _dioClient;
  
  RemoteDataSource(this._dioClient);
  
  Future<T> request<T>(
    String path, {
    Map<String, dynamic>? params,
  }) async {
    final request = () async {
      final response = await _dioClient._dio.get(
        path,
        queryParameters: params,
      );
      return ResponseHandler.handleResponse<T>(response);
    };
    return RetryHandler().withRetry(request);
  }
}