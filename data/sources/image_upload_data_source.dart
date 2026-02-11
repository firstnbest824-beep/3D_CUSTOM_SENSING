import 'package:dio/dio.dart';
import 'package:image_compressor/image_compressor.dart';
import 'dart:io';
import 'package:async/async.dart';

class ImageUploadDataSource {
  final Dio _dio;
  final ThrottleNetworkService _throttleService;

  ImageUploadDataSource(this._dio, this._throttleService);

  Future<UploadResult> uploadImage(File image, String token) async {
    try {
      final compressedImage = await compressImage(image);
      
      return await _throttleService.uploadWithThrottle(
        "/upload/image",
        compressedImage,
        token,
      );
    } catch (e) {
      if (e is UploadException) {
        throw e;
      }
      throw UploadException(message: '업로드 실패: $e');
    }
  }

  Future<File> compressImage(File image) async {
    final result = await ImageCompressor.compress(
      image,
      quality: 85,
      maxWidth: 1920,
      maxHeight: 1080,
    );
    return File(result.path);
  }
}