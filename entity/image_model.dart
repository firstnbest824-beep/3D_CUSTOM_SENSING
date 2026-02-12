class ImageModel {
  final int width;
  final int height;
  final int quality;
  final Uint8List imageData;

  ImageModel({
    required this.width,
    required this.height,
    required this.quality,
    required this.imageData,
  });

  factory ImageModel.fromBytes({
    required Uint8List bytes,
    required int width,
    required int height,
    int quality = 85,
  }) {
    return ImageModel(
      width: width,
      height: height,
      quality: quality,
      imageData: bytes,
    );
  }

  Uint8List toByteArray() {
    return imageData;
  }
}