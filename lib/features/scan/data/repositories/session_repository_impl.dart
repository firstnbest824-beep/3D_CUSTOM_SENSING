import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:scanner_app/features/scan/domain/entities/scan_session.dart';
import 'package:scanner_app/features/scan/domain/repositories/session_repository.dart';
import 'package:uuid/uuid.dart';

class SessionRepositoryImpl implements SessionRepository {
  final _uuid = const Uuid();
  // Simple in-memory cache for now (could be SQLite/Hive later)
  final Map<String, ScanSession> _sessions = {};

  @override
  Future<ScanSession> createSession() async {
    final id = _uuid.v4();
    final session = ScanSession(
      id: id,
      createdAt: DateTime.now(),
      status: ScanStatus.idle,
    );
    _sessions[id] = session;
    
    // Create folders
    final docsDir = await getApplicationDocumentsDirectory();
    final sessionDir = Directory('${docsDir.path}/sessions/$id');
    await sessionDir.create(recursive: true);
    await Directory('${sessionDir.path}/before').create();
    await Directory('${sessionDir.path}/after').create();
    
    return session;
  }

  @override
  Future<ScanSession> savePhoto(String sessionId, String tempPath, bool isBefore) async {
    final session = _sessions[sessionId];
    if (session == null) throw Exception('Session not found');

    final docsDir = await getApplicationDocumentsDirectory();
    final type = isBefore ? 'before' : 'after';
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final destPath = '${docsDir.path}/sessions/$sessionId/$type/$fileName';

    await File(tempPath).copy(destPath);
    // Cleanup temp file if needed (camera plugin might handle this differently, but safe to ignore for now)

    final updatedSession = session.copyWith(
      beforePhotos: isBefore ? [...session.beforePhotos, destPath] : session.beforePhotos,
      afterPhotos: !isBefore ? [...session.afterPhotos, destPath] : session.afterPhotos,
    );
    _sessions[sessionId] = updatedSession;
    return updatedSession;
  }

  @override
  Future<ScanSession?> getSession(String id) async {
    return _sessions[id];
  }

  @override
  Future<void> updateStatus(String sessionId, ScanStatus status) async {
    final session = _sessions[sessionId];
    if (session != null) {
      _sessions[sessionId] = session.copyWith(status: status);
    }
  }

  @override
  Future<void> updateSession(ScanSession session) async {
    _sessions[session.id] = session;
  }

  @override
  Future<void> deleteSession(String id) async {
    _sessions.remove(id);
  }
}
