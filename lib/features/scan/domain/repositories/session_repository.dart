import 'package:scanner_app/features/scan/domain/entities/scan_session.dart';

abstract class SessionRepository {
  Future<ScanSession> createSession();
  Future<ScanSession> savePhoto(String sessionId, String tempPath, bool isBefore);
  Future<ScanSession?> getSession(String id);
  Future<void> updateStatus(String sessionId, ScanStatus status);
  Future<void> updateSession(ScanSession session);
  Future<void> deleteSession(String id);
}
