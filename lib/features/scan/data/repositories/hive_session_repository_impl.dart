import 'dart:io';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:scanner_app/features/scan/domain/entities/scan_session.dart';
import 'package:scanner_app/features/scan/domain/repositories/session_repository.dart';
import 'package:uuid/uuid.dart';

class HiveSessionRepositoryImpl implements SessionRepository {
  final Box<ScanSession> _box;
  final _uuid = const Uuid();

  HiveSessionRepositoryImpl(this._box);

  @override
  Future<ScanSession> createSession() async {
    final id = _uuid.v4();
    final session = ScanSession(
      id: id,
      createdAt: DateTime.now(),
      status: ScanStatus.idle,
    );
    
    await _box.put(id, session);
    
    // Create folders
    final docsDir = await getApplicationDocumentsDirectory();
    final sessionDir = Directory('${docsDir.path}/sessions/$id');
    if (!await sessionDir.exists()) {
      await sessionDir.create(recursive: true);
    }
    await Directory('${sessionDir.path}/before').create();
    await Directory('${sessionDir.path}/after').create();
    
    return session;
  }

  @override
  Future<ScanSession> savePhoto(String sessionId, String tempPath, bool isBefore) async {
    final session = _box.get(sessionId);
    if (session == null) throw Exception('Session not found');

    final docsDir = await getApplicationDocumentsDirectory();
    final type = isBefore ? 'before' : 'after';
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final destPath = '${docsDir.path}/sessions/$sessionId/$type/$fileName';

    await File(tempPath).copy(destPath);

    final updatedSession = session.copyWith(
      beforePhotos: isBefore ? [...session.beforePhotos, destPath] : session.beforePhotos,
      afterPhotos: !isBefore ? [...session.afterPhotos, destPath] : session.afterPhotos,
    );
    
    await _box.put(sessionId, updatedSession);
    return updatedSession;
  }

  @override
  Future<ScanSession?> getSession(String id) async {
    return _box.get(id);
  }

  @override
  Future<void> updateStatus(String sessionId, ScanStatus status) async {
    final session = _box.get(sessionId);
    if (session != null) {
      final updatedSession = session.copyWith(status: status);
      await _box.put(sessionId, updatedSession);
    }
  }

  @override
  Future<void> updateSession(ScanSession session) async {
    await _box.put(session.id, session);
  }

  @override
  Future<void> deleteSession(String id) async {
    await _box.delete(id);
    
    final docsDir = await getApplicationDocumentsDirectory();
    final sessionDir = Directory('${docsDir.path}/sessions/$id');
    if (await sessionDir.exists()) {
      await sessionDir.delete(recursive: true);
    }
  }
}
