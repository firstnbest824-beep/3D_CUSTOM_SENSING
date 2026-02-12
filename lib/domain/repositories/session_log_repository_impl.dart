import 'package:dio/dio.dart';
import '../session_log_repository.dart';

class SessionLogRepositoryImpl implements SessionLogRepository {
  final Dio _dio;

  SessionLogRepositoryImpl(this._dio);

  @override
  Future<void> logSession(SessionLog sessionLog) async {
    try {
      await _dio.post(
        '/api/log-session',
        data: {
          'timestamp': sessionLog.timestamp,
          'volume': sessionLog.volume,
          'blockage_percentage': sessionLog.blockagePercentage,
        },
      );
    } catch (e) {
      throw Exception('Session logging failed: $e');
    }
  }
}