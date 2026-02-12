import 'package:dio/dio.dart';
import 'package:image/image.dart' as img;
import 'package:your_app/native_camera_view.dart';

class ScannerRepository {
  final DioClient _dioClient;
  final NativeCameraView _cameraView;

  ScannerRepository(this._dioClient, this._cameraView);

  Future<void> captureAndSendImage() async {
    try {
      final image = await _cameraView.captureImage();
      final compressedImage = await _compressImage(image);
      final resizedImage = await _resizeImage(compressedImage, width: 1920, height: 1080);
      
      final stream = Stream.fromBytes(resizedImage);
      final options = RequestOptions(
        headers: {
          'Content-Type': 'image/jpeg',
        },
        data: stream,
      );

      await _dioClient.sendImage(options);
    } on Exception catch (e) {
      throw Exception('Failed to process and send image: $e');
    }
  }

  Future<Uint8List> _compressImage(Uint8List image) async {
    final decodedImage = img.decodeJpg(image);
    final compressedImage = img.encodeJpg(decodedImage, quality: 85);
    return compressedImage;
  }

  Future<Uint8List> _resizeImage(Uint8List image, {required int width, required int height}) async {
    final decodedImage = img.decodeImage(image);
    final resizedImage = img.copyResize(decodedImage, width: width, height: height);
    final jpegImage = img.encodeJpg(resizedImage);
    return jpegImage;
  }
}