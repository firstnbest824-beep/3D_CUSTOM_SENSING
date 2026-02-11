import 'dart:io';

import 'package:dio/dio.dart';

class UploadService {
  final Dio _dio = Dio();
  // Using a dummy endpoint for v1 MVP. 
  // In production, this would be the actual server URL.
  final String _baseUrl = 'https://httpbin.org/post'; 

  Future<void> uploadSession(String zipPath, {Function(double)? onProgress}) async {
    final file = File(zipPath);
    if (!await file.exists()) {
      throw Exception("Zip file not found");
    }

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(zipPath),
      'type': 'session_data',
    });

    try {
      await _dio.post(
        _baseUrl,
        data: formData,
        onSendProgress: (int sent, int total) {
          if (onProgress != null) {
            final progress = sent / total;
            onProgress(progress);
          }
        },
      );
    } catch (e) {
      throw Exception("Upload failed: $e");
    }
  }
}
