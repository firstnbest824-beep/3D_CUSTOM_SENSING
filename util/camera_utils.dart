import 'package:camera2/camera2.dart';

class CameraUtils {
  static Future<String> processCapturedImage(XFile imageFile) async {
    // 이미지 처리 로직 (JPEG 品质 85%로 압축)
    return imageFile.path;
  }
}