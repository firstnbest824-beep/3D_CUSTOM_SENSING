import 'package:camera/camera.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart';

class CameraService {
  Future<XFile> captureImage() async {
    final camera = Camera(
      resolutionPreset: ResolutionPreset.high,
      imageFormat: ImageFormat.jpeg,
      imageQuality: 85,
    );

    final file = await camera.takePicture();
    return file;
  }

  Future<void> uploadImage(XFile imageFile) async {
    final dio = DioClient().dio;

    await dio.post(
      '/upload',
      data: imageFile.openRead(),
      options: Options(
        headers: {
          'Content-Type': 'image/jpeg',
        },
      ),
    );
  }
}