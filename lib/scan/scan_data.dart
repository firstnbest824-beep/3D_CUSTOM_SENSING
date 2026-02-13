import '../geometry/math_vec3.dart';

class Plane {
  const Plane({required this.n, required this.d});

  final Vec3 n;
  final double d;

  double signedDistance(Vec3 p) => n.dot(p) + d;

  Map<String, dynamic> toJson() => <String, dynamic>{'n': n.toJson(), 'd': d};
}

class CleanModel {
  const CleanModel({
    required this.rimPlane,
    required this.bottomPlane,
    required this.sizeX,
    required this.sizeY,
    required this.dFull,
    this.rimRectCornersWorld = const <Vec3>[],
  });

  final Plane rimPlane;
  final Plane bottomPlane;
  final double sizeX;
  final double sizeY;
  final double dFull;
  final List<Vec3> rimRectCornersWorld;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'rimPlane': rimPlane.toJson(),
        'bottomPlane': bottomPlane.toJson(),
        'sizeX': sizeX,
        'sizeY': sizeY,
        'dFull': dFull,
        'rimRectCornersWorld': rimRectCornersWorld.map((e) => e.toJson()).toList(),
      };
}

class DirtyProjectedPoint {
  const DirtyProjectedPoint(this.a, this.b, this.d);

  final double a;
  final double b;
  final double d;
}

class DirtyPrepResult {
  const DirtyPrepResult({
    required this.projected,
    required this.totalInputPoints,
    required this.usablePoints,
    required this.usableRatio,
  });

  final List<DirtyProjectedPoint> projected;
  final int totalInputPoints;
  final int usablePoints;
  final double usableRatio;
}

class HeightGrid {
  const HeightGrid({
    required this.delta,
    required this.nx,
    required this.ny,
    required this.minD,
    required this.filledCells,
    required this.coverage,
    this.minMinD,
    this.meanMinD,
    this.maxMinD,
  });

  final double delta;
  final int nx;
  final int ny;
  final List<double> minD;
  final int filledCells;
  final double coverage;
  final double? minMinD;
  final double? meanMinD;
  final double? maxMinD;
}

class ScanData {
  List<Vec3> dirtyPointsWorld = <Vec3>[];
  List<Vec3> cleanPointsWorld = <Vec3>[];
  CleanModel? cleanModel;
  DirtyPrepResult? dirtyPrep;
  HeightGrid? dirtyGrid;
  double? dirtyVolumeCm3;

  bool get hasCleanModel => cleanModel != null;

  void reset() {
    dirtyPointsWorld = <Vec3>[];
    cleanPointsWorld = <Vec3>[];
    cleanModel = null;
    dirtyPrep = null;
    dirtyGrid = null;
    dirtyVolumeCm3 = null;
  }
}
