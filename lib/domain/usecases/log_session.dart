import '../repositories/session_log_repository.dart';

class LogSession {
  final SessionLogRepository _sessionLogRepository;

  LogSession(this._sessionLogRepository);

  Future<void> call(SessionLog sessionLog) async {
    await _sessionLogRepository.logSession(sessionLog);
  }
}