class PhotoEntity {
  final int width;
  final int height;
  final int quality;
  final Uint8List data;

  PhotoEntity({
    required this.width,
    required this.height,
    required this.quality,
    required this.data,
  });

  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
      'quality': quality,
      'data': data,
    };
  }

  factory PhotoEntity.fromJson(Map<String, dynamic> json) {
    return PhotoEntity(
      width: json['width'],
      height: json['height'],
      quality: json['quality'],
      data: json['data'].cast<Uint8List>(),
    );
  }
}