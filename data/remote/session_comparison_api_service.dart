import 'package:dio/dio.dart';

class SessionComparisonApiService {
  final Dio _dio;

  SessionComparisonApiService(this._dio);

  Future<ComparisonData> getSessionComparison(String sessionId) async {
    final response = await _dio.post(
      '/api/session/comparison',
      data: {'session_id': sessionId},
    );
    return ComparisonData.fromJson(response.data);
  }
}