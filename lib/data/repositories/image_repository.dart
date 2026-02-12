import 'package:dio/dio.dart';
import 'package:dio/dio.dart' as dio;

class ImageRepository {
  final DioClient _dioClient;

  ImageRepository(this._dioClient);

  Future<void> uploadImage(XFile imageFile) async {
    final dio = _dioClient.dio;
    const maxRetries = 3;
    var attempt = 0;

    while (attempt < maxRetries) {
      try {
        await dio.post(
          '/upload',
          data: imageFile.openRead(),
          options: Options(
            headers: {
              'Content-Type': 'image/jpeg',
            },
          ),
        );
        break;
      } on DioError catch (error) {
        if (error.type == DioErrorType.connectTimeout ||
            error.type == DioErrorType.receiveTimeout) {
          if (attempt >= maxRetries) rethrow;
          attempt++;
          await Future.delayed(const Duration(milliseconds: 500));
        } else {
          rethrow;
        }
      }
    }
  }
}