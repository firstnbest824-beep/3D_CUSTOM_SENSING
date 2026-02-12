import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;
import 'dart:typed_data';
import 'package:stream/stream.dart';

class CameraDataSource {
  Future<ByteStream> captureHighResolutionImage() async {
    final camera = await _getCamera();
    final image = await camera.takePicture();
    
    // Set JPEG quality to 85%
    final jpeg = img.JpegEncoder.withQuality(85);
    final encodedImage = jpeg.encodeImage(image);
    
    // Convert to ByteStream
    final byteStream = ByteStream(encodedImage.toList());
    
    return byteStream;
  }

  // Helper method to get camera instance
  Future<Camera> _getCamera() async {
    final cameras = await availableCameras();
    final camera = cameras.first;
    return camera;
  }
}