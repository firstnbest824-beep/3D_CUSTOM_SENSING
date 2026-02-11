import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:your_app_name/models/upload_response_model.dart';

class StreamUploadService {
  final Dio _dio;
  
  StreamUploadService({required String baseUrl}) 
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: 500,
          receiveTimeout: 500,
        ));

  Future<UploadResponseModel> uploadImage({
    required XFile image,
    required String uploadUrl,
  }) async {
    try {
      final formData = FormData.fromMap({
        'image': MultipartStream.fromBytes(
          await image.readAsBytes(),
          filename: image.name,
          headers: {
            'Content-Type': 'application/octet-stream',
          },
        ),
      });

      final response = await _dio.post(
        uploadUrl,
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
        onSendProgress: (int sent, int total) {
          // Handle progress updates here
          // e.g., notify UI about upload progress
          print('Uploaded: $sent bytes of $total bytes');
        },
      );

      if (response.statusCode == 200) {
        return UploadResponseModel.fromJson(response.data);
      } else {
        throw Exception('Upload failed: ${response.statusMessage}');
      }
    } on DioError catch (e) {
      if (e.type == DioErrorType.connectTimeout) {
        throw Exception('Connection timeout. Please try again.');
      } else if (e.type == DioErrorType.receiveTimeout) {
        throw Exception('Receive timeout. Please try again.');
      } else {
        throw Exception('Upload failed: ${e.message}');
      }
    } finally {
      // Cleanup resources if needed
    }
  }

  void dispose() {
    _dio.close();
  }
}