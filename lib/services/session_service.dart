import 'package:dio/dio.dart';
import 'package:riverpod/riverpod.dart';
import 'package:base64/base64.dart';
import 'package:image/image.dart' as img;

class SessionService {
  final Dio _dio;

  SessionService(this._dio);

  Future<SessionResponse> createSession(
    String imageData,
  ) async {
    // Validate input
    if (!isValidImage(imageData)) {
      throw SessionError('Invalid image format');
    }

    // Base64 encoding
    final bytes = img.decodeImage(imageData);
    final base64Image = base64Encode(bytes);

    try {
      final response = await _dio.post(
        '/api/v1/sessions',
        data: {'image': base64Image},
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await getToken()}',
          },
        ),
      );

      return SessionResponse(
        sessionId: response.data['sessionId'],
        expiresAt: response.data['expiresAt'],
      );
    } on DioError catch (e) {
      if (e.response != null) {
        throw SessionError(e.response!.data['message']);
      } else {
        throw SessionError('Network error');
      }
    }
  }

  bool isValidImage(String imageData) {
    // Implement image validation logic
    return true;
  }
}

class SessionResponse {
  final String sessionId;
  final String expiresAt;

  SessionResponse({required this.sessionId, required this.expiresAt});
}

class SessionError implements Exception {
  final String message;

  SessionError(this.message);
}