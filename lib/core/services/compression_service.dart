import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:scanner_app/features/scan/domain/entities/scan_session.dart';

class CompressionService {
  Future<String> createSessionPackage(ScanSession session) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final sessionDir = Directory(p.join(docsDir.path, 'sessions', session.id));
    
    // 1. Generate metadata.json
    final metadata = {
      'id': session.id,
      'createdAt': session.createdAt.toIso8601String(),
      'status': session.status.toString(),
      'latitude': session.latitude,
      'longitude': session.longitude,
      'photoCount': {
        'before': session.beforePhotos.length,
        'after': session.afterPhotos.length,
      }
    };
    
    final metadataFile = File(p.join(sessionDir.path, 'metadata.json'));
    await metadataFile.writeAsString(jsonEncode(metadata));
    
    // 2. Create ZIP
    final encoder = ZipFileEncoder();
    final zipPath = p.join(sessionDir.path, '${session.id}.zip');
    encoder.create(zipPath);
    
    // Add metadata
    encoder.addFile(metadataFile);
    
    // Add Before photos
    final beforeDir = Directory(p.join(sessionDir.path, 'before'));
    if (await beforeDir.exists()) {
      await encoder.addDirectory(beforeDir, followLinks: false);
    }
    
    // Add After photos
    final afterDir = Directory(p.join(sessionDir.path, 'after'));
    if (await afterDir.exists()) {
      await encoder.addDirectory(afterDir, followLinks: false);
    }
    
    encoder.close();
    
    return zipPath;
  }
}
