import 'package:image/image.dart' as img;

class ImageUtils {
  static Future<Uint8List> resizeAndCompressImage(
    Uint8List imageBytes, {
    int width = 512,
  }) async {
    final image = img.decodePng(imageBytes);
    final resizedImage = img.copyResize(image, width: width);
    final compressedImage = img.encodePng(resizedImage);

    return compressedImage;
  }
}