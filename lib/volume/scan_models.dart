import 'box_model.dart';
import 'vec3.dart';
import 'volume_estimator.dart';

enum ScanStep {
  beforeDirty,
  afterClean,
  complete,
}

class ScanData {
  ScanData({
    List<Vec3>? dirtyPointsWorld,
    List<Vec3>? cleanPointsWorld,
    this.boxModel,
    this.heightMap,
    this.estimatedVolumeCm3,
    QualityMetrics? quality,
  })  : dirtyPointsWorld = dirtyPointsWorld ?? <Vec3>[],
        cleanPointsWorld = cleanPointsWorld ?? <Vec3>[],
        quality = quality ?? const QualityMetrics(insidePointRatio: 0, cellCoverage: 0);

  List<Vec3> dirtyPointsWorld;
  List<Vec3> cleanPointsWorld;
  BoxModel? boxModel;
  HeightMap? heightMap;
  double? estimatedVolumeCm3;
  QualityMetrics quality;

  void clear() {
    dirtyPointsWorld = <Vec3>[];
    cleanPointsWorld = <Vec3>[];
    boxModel = null;
    heightMap = null;
    estimatedVolumeCm3 = null;
    quality = const QualityMetrics(insidePointRatio: 0, cellCoverage: 0);
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'dirtyPointsWorld': dirtyPointsWorld.map((Vec3 p) => p.toJson()).toList(),
      'cleanPointsWorld': cleanPointsWorld.map((Vec3 p) => p.toJson()).toList(),
      'boxModel': boxModel?.toJson(),
      'heightMap': heightMap?.toJson(),
      'estimatedVolumeCm3': estimatedVolumeCm3,
      'quality': quality.toJson(),
    };
  }
}
