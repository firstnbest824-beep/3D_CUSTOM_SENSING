import 'package:dio/dio.dart';
import 'package:dio/transformer.dart';
import 'dart:io';
import 'package:async/async.dart';

class UploadResult {
  final String filename;
  final int statusCode;

  UploadResult({required this.filename, required this.statusCode});
}

class UploadException implements Exception {
  final String message;
  final String? code;

  UploadException({required this.message, this.code});
}

class ThrottleNetworkService {
  final Dio _dio;

  ThrottleNetworkService(this._dio);

  Future<UploadResult> uploadWithThrottle(String url, File file, String token) async {
    final stream = file.openRead();
    final length = await file.length();

    _dio.options.headers['Authorization'] = 'Bearer $token';

    return _dio.post(
      url,
      data: stream.transform(
        StreamTransformer.fromBytes((bytes) {
          sleep(const Duration(milliseconds: 8));
          return bytes;
        }),
      ),
      cancelToken: CancelToken(),
      onReceiveProgress: (received, total) {
        // 진행률 업데이트
      },
    ).catchError((error) {
      if (error is DioError) {
        throw UploadException(
          message: '서버 응답 오류: ${error.response?.statusCode}',
          code: error.response?.statusCode.toString(),
        );
      }
      throw UploadException(message: '업로드 실패: $error');
    });
  }
}