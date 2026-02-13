import 'matrix4.dart';

class BoxModel {
  const BoxModel({
    required this.worldToBox,
    required this.sizeX,
    required this.sizeY,
    required this.sizeZ,
    this.margin = 0.02,
  });

  final Matrix4 worldToBox;
  final double sizeX;
  final double sizeY;
  final double sizeZ;
  final double margin;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'worldToBox': worldToBox.toJson(),
      'sizeX': sizeX,
      'sizeY': sizeY,
      'sizeZ': sizeZ,
      'margin': margin,
    };
  }
}
