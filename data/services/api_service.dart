import 'package:dio/dio.dart';
import 'package:your_app/domain/models/camera_image.dart';
import 'package:your_app/domain/models/metadata/capture_metadata.dart';

class ApiService {
  final Dio _dio;

  ApiService(this._dio);

  Future<void> uploadImageWithMetadata({
    required CameraImage image,
    required CaptureMetadata metadata,
  }) async {
    final formData = FormData.fromMap({
      'image': MultipartFile.fromBytes(
        image.imageBytes,
        filename: 'image.jpg',
        contentType: MediaType.parse('image/jpeg'),
      ),
      'metadata': jsonEncode(metadata.toJson()),
    });

    await _dio.post(
      '/upload',
      data: formData,
      options: Options(
        headers: {
          'Content-Type': 'multipart/form-data',
        },
      ),
    );
  }
}