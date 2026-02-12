import 'package:image/image.dart' as img;

class ImageHelper {
  static Future<String> processImage(String imagePath) async {
    final image = await img.decodeImage(imagePath);
    final processedImage = img.encodePng(image);
    return base64Encode(processedImage);
  }
}